import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/firestore_write.dart';
import '../domain/entities/collection_entity.dart';
import '../domain/entities/poem_card_entity.dart';

/// Cards and collections, stored in Firestore under `users/{uid}`.
///
/// Firestore's built-in offline persistence acts as the local cache, so the
/// library works offline and stays scoped to the signed-in user.
class LibraryRepository {
  LibraryRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _cards(String uid) =>
      _db.collection('users').doc(uid).collection('cards');

  CollectionReference<Map<String, dynamic>> _collections(String uid) =>
      _db.collection('users').doc(uid).collection('collections');

  // ---------------------------------------------------------------- cards

  Stream<List<PoemCardEntity>> watchCards(String uid) {
    return _cards(uid).snapshots().map((s) {
      final cards = s.docs.map((d) => PoemCardEntity.fromMap(d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return cards;
    });
  }

  Future<void> saveCard(PoemCardEntity card) =>
      commitWrite(_cards(card.uid).doc(card.id).set(card.toMap()));

  /// Deletes a card and removes it from every collection that references it.
  Future<void> deleteCard(String uid, String cardId) async {
    final batch = _db.batch();
    batch.delete(_cards(uid).doc(cardId));
    final query = _collections(uid).where('cardIds', arrayContains: cardId);
    QuerySnapshot<Map<String, dynamic>> referencing;
    try {
      referencing = await query.get().timeout(const Duration(seconds: 4));
    } catch (_) {
      referencing = await query.get(const GetOptions(source: Source.cache));
    }
    for (final doc in referencing.docs) {
      batch.update(doc.reference, {
        'cardIds': FieldValue.arrayRemove([cardId]),
      });
    }
    await commitWrite(batch.commit());
  }

  // ---------------------------------------------------------- collections

  Stream<List<CollectionEntity>> watchCollections(String uid) {
    return _collections(uid).snapshots().map((s) {
      final list = s.docs.map((d) => CollectionEntity.fromMap(d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> saveCollection(CollectionEntity collection) => commitWrite(
      _collections(collection.uid).doc(collection.id).set(collection.toMap()));

  Future<void> deleteCollection(String uid, String collectionId) =>
      commitWrite(_collections(uid).doc(collectionId).delete());

  Future<void> addCardToCollection(String uid, String collectionId, String cardId) =>
      commitWrite(_collections(uid).doc(collectionId).update({
        'cardIds': FieldValue.arrayUnion([cardId]),
      }));

  Future<void> removeCardFromCollection(String uid, String collectionId, String cardId) =>
      commitWrite(_collections(uid).doc(collectionId).update({
        'cardIds': FieldValue.arrayRemove([cardId]),
      }));
}
