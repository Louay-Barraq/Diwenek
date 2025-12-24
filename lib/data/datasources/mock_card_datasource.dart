import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/card_entity.dart';

// Mock data store
final Map<String, CardEntity> _cardsDb = {
  'card1': const CardEntity(
    id: 'card1',
    poemId: 'poem1',
    fontName: 'Amiri',
    fontSize: 24.0,
    backgroundColor: Colors.white,
    textColor: Colors.black,
  ),
  'card2': const CardEntity(
    id: 'card2',
    poemId: 'poem2',
    fontName: 'Noto Naskh Arabic',
    fontSize: 20.0,
    backgroundColor: Color(0xFFFFFDE7), // Light yellow
    textColor: Colors.black,
  ),
  'card3': const CardEntity(
    id: 'card3',
    poemId: 'poem3',
    fontName: 'Cairo',
    fontSize: 22.0,
    backgroundColor: Colors.white,
    textColor: Colors.black,
  ),
  'card4': const CardEntity(
    id: 'card4',
    poemId: 'poem4',
    fontName: 'Amiri',
    fontSize: 26.0,
    backgroundColor: Color(0xFFF9FAFB),
    textColor: Colors.black,
  ),
};

abstract class CardDataSource {
  Future<CardEntity> getCardById(String id);
  Future<List<CardEntity>> getAllCards();
  Future<List<CardEntity>> getCardsByPoemId(String poemId);
  Future<List<CardEntity>> getCardsByCollectionId(String collectionId);
  Future<void> createCard(CardEntity card);
  Future<void> updateCard(CardEntity card);
  Future<void> deleteCard(String id);
}

class MockCardDataSource implements CardDataSource {
  final _random = Random();
  final _uuid = const Uuid();

  @override
  Future<CardEntity> getCardById(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final card = _cardsDb[id];
    if (card == null) {
      throw Exception('Card not found');
    }
    return card;
  }

  @override
  Future<List<CardEntity>> getAllCards() async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(800) + 300));
    return _cardsDb.values.toList();
  }

  @override
  Future<List<CardEntity>> getCardsByPoemId(String poemId) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    return _cardsDb.values.where((card) => card.poemId == poemId).toList();
  }

  @override
  Future<List<CardEntity>> getCardsByCollectionId(String collectionId) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    return _cardsDb.values.where((card) => card.collectionId == collectionId).toList();
  }

  @override
  Future<void> createCard(CardEntity card) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final newCard = card.copyWith(id: _uuid.v4());
    _cardsDb[newCard.id] = newCard;
  }

  @override
  Future<void> updateCard(CardEntity card) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_cardsDb.containsKey(card.id)) {
      throw Exception('Card not found for update');
    }
    _cardsDb[card.id] = card;
  }

  @override
  Future<void> deleteCard(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_cardsDb.containsKey(id)) {
      throw Exception('Card not found for deletion');
    }
    _cardsDb.remove(id);
  }
}

// Add copyWith method to CardEntity
extension CardEntityCopyWith on CardEntity {
  CardEntity copyWith({
    String? id,
    String? poemId,
    String? collectionId,
    String? fontName,
    double? fontSize,
    TextAlign? textAlign,
    Color? backgroundColor,
    Color? textColor,
    String? backgroundAsset,
  }) {
    return CardEntity(
      id: id ?? this.id,
      poemId: poemId ?? this.poemId,
      collectionId: collectionId ?? this.collectionId,
      fontName: fontName ?? this.fontName,
      fontSize: fontSize ?? this.fontSize,
      textAlign: textAlign ?? this.textAlign,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      backgroundAsset: backgroundAsset ?? this.backgroundAsset,
    );
  }
}
