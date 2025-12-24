import 'package:equatable/equatable.dart';

class CollectionEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final List<String> cardIds; // List of Card IDs
  final DateTime createdAt;

  const CollectionEntity({
    required this.id,
    required this.name,
    this.description,
    this.cardIds = const [],
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, description, cardIds, createdAt];
}
