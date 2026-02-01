import 'package:equatable/equatable.dart';

class CollectionEntity extends Equatable {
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

  @override
  List<Object?> get props => [id, uid, name, cardIds, createdAt, colorValue];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'name': name,
      'cardIds': cardIds,
      'createdAt': createdAt.toIso8601String(),
      'colorValue': colorValue,
    };
  }

  factory CollectionEntity.fromMap(Map<String, dynamic> map) {
    return CollectionEntity(
      id: map['id'] ?? '',
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      cardIds: List<String>.from(map['cardIds'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      colorValue: map['colorValue'],
    );
  }
}
