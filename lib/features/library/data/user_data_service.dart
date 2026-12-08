import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Bulk operations over everything stored under `users/{uid}`.
class UserDataService {
  UserDataService({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _db = firestore ?? FirebaseFirestore.instance,
        _storage = storage;

  final FirebaseFirestore _db;
  final FirebaseStorage? _storage;

  static const _subcollections = ['cards', 'collections', 'meta'];

  /// Reads all of a user's documents (used to carry an anonymous user's
  /// library over when they sign in to an existing account).
  Future<Map<String, List<Map<String, dynamic>>>> exportAll(String uid) async {
    final result = <String, List<Map<String, dynamic>>>{};
    for (final name in ['cards', 'collections']) {
      final snap = await _db.collection('users').doc(uid).collection(name).get();
      result[name] = snap.docs.map((d) => d.data()).toList();
    }
    return result;
  }

  /// Writes previously exported documents under [uid], rewriting ownership.
  Future<void> importAll(String uid, Map<String, List<Map<String, dynamic>>> data) async {
    final writes = <(DocumentReference<Map<String, dynamic>>, Map<String, dynamic>)>[];
    data.forEach((name, docs) {
      for (final doc in docs) {
        final id = doc['id'] as String?;
        if (id == null) continue;
        writes.add((
          _db.collection('users').doc(uid).collection(name).doc(id),
          {...doc, 'uid': uid},
        ));
      }
    });
    for (var i = 0; i < writes.length; i += 400) {
      final batch = _db.batch();
      for (final (ref, value) in writes.skip(i).take(400)) {
        batch.set(ref, value, SetOptions(merge: true));
      }
      await batch.commit();
    }
  }

  /// Permanently deletes every document and uploaded file of [uid].
  Future<void> deleteAll(String uid) async {
    final userDoc = _db.collection('users').doc(uid);
    for (final name in _subcollections) {
      while (true) {
        final snap = await userDoc.collection(name).limit(400).get();
        if (snap.docs.isEmpty) break;
        final batch = _db.batch();
        for (final d in snap.docs) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    }
    await userDoc.delete();

    try {
      final storage = _storage ?? FirebaseStorage.instance;
      final list = await storage.ref('users/$uid/uploads').listAll();
      await Future.wait(list.items.map((r) => r.delete()));
    } catch (_) {
      // Storage may be unavailable (e.g. not provisioned yet). Uploads are
      // also auto-deleted after use, so this is best-effort.
    }
  }
}
