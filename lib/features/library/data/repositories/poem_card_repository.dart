import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';

class PoemCardRepository {
  final FirebaseFirestore _firestore;
  final Box _box;

  PoemCardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _box = Hive.box('poem_cards');

  // Collection reference for a specific user's cards
  CollectionReference<Map<String, dynamic>> _userCardsRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('cards');
  }

  // Save a new card
  Future<void> saveCard(PoemCardEntity card) async {
    // 1. Save to Remote
    await _userCardsRef(card.uid).doc(card.id).set(card.toMap());
    // 2. Save to Local
    await _box.put(card.id, card.toMap());
  }

  // Get all cards for a user
  Stream<List<PoemCardEntity>> getUserCards(String uid) async* {
    // 1. Emit cached data immediately
    yield getCachedCards();

    // 2. Listen to Remote and update
    yield* _userCardsRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final cards = snapshot.docs.map((doc) => PoemCardEntity.fromMap(doc.data())).toList();
      
      // Update local cache
      _box.clear(); // Clear old cache to sync perfectly with remote
      for (var card in cards) {
        _box.put(card.id, card.toMap());
      }
      
      return cards;
    });
  }

  // Delete a card
  Future<void> deleteCard(String uid, String cardId) async {
    // Delete from both
    await _userCardsRef(uid).doc(cardId).delete();
    await _box.delete(cardId);
  }

  // Method to get cached cards ONLY (for true offline)
  List<PoemCardEntity> getCachedCards() {
    return _box.values
        .map((data) => PoemCardEntity.fromMap(Map<String, dynamic>.from(data)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
