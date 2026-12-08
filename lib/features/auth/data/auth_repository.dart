import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/app_exception.dart';
import '../../library/data/user_data_service.dart';
import '../domain/app_user.dart';

/// Thrown by [AuthRepository.deleteAccount] when Firebase needs a fresh
/// sign-in before deleting. The UI should call [AuthRepository.reauthenticate].
class ReauthRequiredException extends AppException {
  const ReauthRequiredException()
      : super('لأمانك، يرجى تأكيد هويتك قبل حذف الحساب.', code: 'requires-recent-login');
}

class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    UserDataService? userData,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _google = googleSignIn ?? GoogleSignIn.instance,
        _userData = userData ?? UserDataService();

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final UserDataService _userData;
  bool _googleReady = false;

  Stream<AppUser?> get userChanges => _auth.userChanges().map(_map);

  AppUser? get currentUser => _map(_auth.currentUser);

  static AppUser? _map(User? u) {
    if (u == null) return null;
    return AppUser(
      uid: u.uid,
      email: u.email,
      displayName: u.displayName,
      photoUrl: u.photoURL,
      isAnonymous: u.isAnonymous,
      providers: u.providerData.map((p) => p.providerId).toList(),
    );
  }

  /// Makes sure there is a signed-in user, creating an anonymous one if
  /// needed. Returns false if anonymous auth is unavailable.
  Future<bool> ensureSignedIn() async {
    if (_auth.currentUser != null) return true;
    try {
      await _auth.signInAnonymously();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Anonymous sign-in unavailable: ${e.code}');
      return false;
    }
  }

  Future<void> _initGoogle() async {
    if (_googleReady) return;
    await _google.initialize();
    _googleReady = true;
  }

  Future<OAuthCredential?> _googleCredential() async {
    await _initGoogle();
    try {
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AppException('تعذّر تسجيل الدخول عبر Google.');
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw const AppException('تعذّر تسجيل الدخول عبر Google.');
    }
  }

  /// Signs in with Google. If the current user is anonymous, the Google
  /// account is linked so the existing library is kept. Returns false if the
  /// user cancelled.
  Future<bool> signInWithGoogle() async {
    final credential = await _googleCredential();
    if (credential == null) return false;
    await _signInOrLink(credential);
    return true;
  }

  Future<void> signInWithEmail({required String email, required String password}) async {
    final credential = EmailAuthProvider.credential(email: email.trim(), password: password);
    final current = _auth.currentUser;
    if (current != null && current.isAnonymous) {
      // Existing account: sign in and carry the anonymous library over.
      await _switchFromAnonymous(current, credential);
    } else {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    }
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = EmailAuthProvider.credential(email: email.trim(), password: password);
    final current = _auth.currentUser;
    final User user;
    if (current != null && current.isAnonymous) {
      user = (await current.linkWithCredential(credential)).user!;
    } else {
      user = (await _auth.createUserWithEmailAndPassword(
              email: email.trim(), password: password))
          .user!;
    }
    if (name.trim().isNotEmpty) await user.updateDisplayName(name.trim());
    await user.reload();
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.setLanguageCode('ar');
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> _signInOrLink(AuthCredential credential) async {
    final current = _auth.currentUser;
    if (current != null && current.isAnonymous) {
      try {
        await current.linkWithCredential(credential);
        await current.reload();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use' || e.code == 'email-already-in-use') {
          await _switchFromAnonymous(current, e.credential ?? credential);
        } else {
          rethrow;
        }
      }
    } else {
      await _auth.signInWithCredential(credential);
    }
  }

  /// Signs in to an existing account and moves the anonymous user's cards
  /// and collections into it, then removes the anonymous user.
  Future<void> _switchFromAnonymous(User anonymous, AuthCredential credential) async {
    Map<String, List<Map<String, dynamic>>> data = const {};
    try {
      data = await _userData.exportAll(anonymous.uid);
    } catch (_) {}
    final anonUid = anonymous.uid;
    final result = await _auth.signInWithCredential(credential);
    final newUid = result.user!.uid;
    if (data.values.any((l) => l.isNotEmpty)) {
      await _userData.importAll(newUid, data);
    }
    debugPrint('Merged anonymous library $anonUid -> $newUid');
  }

  /// Signs out, then immediately starts a fresh anonymous session.
  Future<void> signOut() async {
    try {
      if (_googleReady) await _google.signOut();
    } catch (_) {}
    await _auth.signOut();
    await ensureSignedIn();
  }

  /// Deletes all user data and the account itself.
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    // Check auth freshness first so we don't delete data and then fail.
    if (!user.isAnonymous) {
      final lastSignIn = user.metadata.lastSignInTime;
      if (lastSignIn == null ||
          DateTime.now().difference(lastSignIn) > const Duration(minutes: 5)) {
        throw const ReauthRequiredException();
      }
    }
    await _userData.deleteAll(user.uid);
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') throw const ReauthRequiredException();
      rethrow;
    }
    try {
      if (_googleReady) await _google.disconnect();
    } catch (_) {}
    await ensureSignedIn();
  }

  /// Re-authenticates the current user. Password users must pass [password].
  /// Returns false if the user cancelled.
  Future<bool> reauthenticate({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final providers = user.providerData.map((p) => p.providerId).toList();
    AuthCredential? credential;
    if (providers.contains('google.com')) {
      credential = await _googleCredential();
    } else if (providers.contains('password') && password != null && user.email != null) {
      credential = EmailAuthProvider.credential(email: user.email!, password: password);
    }
    if (credential == null) return false;
    await user.reauthenticateWithCredential(credential);
    return true;
  }
}
