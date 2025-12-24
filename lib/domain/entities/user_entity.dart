import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String handle;
  final int totalLikes;
  final int totalCollections;
  final int totalCards;

  const UserEntity({
    required this.id,
    required this.name,
    required this.handle,
    this.totalLikes = 0,
    this.totalCollections = 0,
    this.totalCards = 0,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        handle,
        totalLikes,
        totalCollections,
        totalCards,
      ];
}
