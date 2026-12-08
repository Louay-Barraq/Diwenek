import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Wraps [FirebaseAppCheck] so a failed token fetch doesn't abort the AI call.
///
/// Firebase AI throws before sending the request when App Check can't produce
/// a token (provider not registered yet, Play Integrity unavailable on the
/// device, debug token missing...). Firestore and Storage carry on without a
/// token in that case, and we do the same: the request goes out without the
/// header and the backend decides. Once App Check is enforced, untokened
/// requests are still rejected server-side, so this weakens nothing.
class TolerantAppCheck implements FirebaseAppCheck {
  TolerantAppCheck(this._inner);

  final FirebaseAppCheck _inner;

  @override
  FirebaseApp get app => _inner.app;

  @override
  set app(FirebaseApp value) => _inner.app = value;

  @override
  Future<String?> getToken([bool? forceRefresh]) async {
    try {
      return await _inner.getToken(forceRefresh);
    } catch (e) {
      debugPrint('App Check token unavailable, sending without it: $e');
      return null;
    }
  }

  @override
  Future<String> getLimitedUseToken() => _inner.getLimitedUseToken();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
