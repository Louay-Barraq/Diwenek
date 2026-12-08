import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_parsing.dart';

@immutable
class CollectionEntity {
  final String id;
  final String uid;
  final String name;
  final List<String> cardIds;
  final DateTime createdAt;
  final int? colorValue;

  const CollectionEntity({
    required this.id,
    required this.uid,
    required this.name,
    required this.cardIds,
    required this.createdAt,
    this.colorValue,
  });

  CollectionEntity copyWith({String? name, List<String>? cardIds, int? colorValue}) {
    return CollectionEntity(
      id: id,
      uid: uid,
      name: name ?? this.name,
      cardIds: cardIds ?? this.cardIds,
      createdAt: createdAt,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'name': name,
        'cardIds': cardIds,
        'createdAt': Timestamp.fromDate(createdAt),
        'colorValue': colorValue,
      };

  factory CollectionEntity.fromMap(Map<String, dynamic> map) {
    return CollectionEntity(
      id: map['id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      cardIds: List<String>.from(map['cardIds'] as List? ?? const []),
      createdAt: parseFirestoreDate(map['createdAt']),
      colorValue: (map['colorValue'] as num?)?.toInt(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CollectionEntity &&
      other.id == id &&
      other.uid == uid &&
      other.name == name &&
      listEquals(other.cardIds, cardIds) &&
      other.createdAt == createdAt &&
      other.colorValue == colorValue;

  @override
  int get hashCode =>
      Object.hash(id, uid, name, Object.hashAll(cardIds), createdAt, colorValue);
}
