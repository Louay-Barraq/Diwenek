import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final bool isAnonymous;

  const UserEntity({
    required this.id,
    required this.isAnonymous,
  });

  @override
  List<Object?> get props => [id, isAnonymous];
}
