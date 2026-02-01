import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CollectionRepository {
  final FirebaseFirestore _firestore;
  final Box _box;

  CollectionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _box = Hive.box('collections');

  CollectionReference<Map<String, dynamic>> _userCollectionsRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('collections');
  }

  // Create or Update Collection
  Future<void> saveCollection(CollectionEntity collection) async {
    // 1. Remote
    await _userCollectionsRef(collection.uid).doc(collection.id).set(collection.toMap());
    // 2. Local
    await _box.put(collection.id, collection.toMap());
  }

  // Get collections for user
  Stream<List<CollectionEntity>> getUserCollections(String uid) async* {
    // 1. Emit cached immediately
    yield getCachedCollections();

    // 2. Listen to Remote
    yield* _userCollectionsRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final collections = snapshot.docs.map((doc) => CollectionEntity.fromMap(doc.data())).toList();
      
      // Update local cache
      _box.clear();
      for (var coll in collections) {
        _box.put(coll.id, coll.toMap());
      }
      
      return collections;
    });
  }

  // Delete Collection
  Future<void> deleteCollection(String uid, String collectionId) async {
    // Delete from both
    await _userCollectionsRef(uid).doc(collectionId).delete();
    await _box.delete(collectionId);
  }

  // Add card to collection
  Future<void> addCardToCollection(String uid, String collectionId, String cardId) async {
    // 1. Remote
    await _userCollectionsRef(uid).doc(collectionId).update({
      'cardIds': FieldValue.arrayUnion([cardId]),
    });
    
    // 2. Local Sync
    final localData = _box.get(collectionId);
    if (localData != null) {
      final collection = CollectionEntity.fromMap(Map<String, dynamic>.from(localData));
      if (!collection.cardIds.contains(cardId)) {
        final updated = CollectionEntity(
          id: collection.id,
          uid: collection.uid,
          name: collection.name,
          cardIds: [...collection.cardIds, cardId],
          createdAt: collection.createdAt,
          colorValue: collection.colorValue,
        );
        await _box.put(collectionId, updated.toMap());
      }
    }
  }

  // Remove card from collection
  Future<void> removeCardFromCollection(String uid, String collectionId, String cardId) async {
    // 1. Remote
    await _userCollectionsRef(uid).doc(collectionId).update({
      'cardIds': FieldValue.arrayRemove([cardId]),
    });
    
    // 2. Local Sync
    final localData = _box.get(collectionId);
    if (localData != null) {
      final collection = CollectionEntity.fromMap(Map<String, dynamic>.from(localData));
      final updatedIds = collection.cardIds.where((id) => id != cardId).toList();
      final updated = CollectionEntity(
          id: collection.id,
          uid: collection.uid,
          name: collection.name,
          cardIds: updatedIds,
          createdAt: collection.createdAt,
          colorValue: collection.colorValue,
      );
      await _box.put(collectionId, updated.toMap());
    }
  }

  // Method to get cached collections ONLY
  List<CollectionEntity> getCachedCollections() {
    return _box.values
        .map((data) => CollectionEntity.fromMap(Map<String, dynamic>.from(data)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
