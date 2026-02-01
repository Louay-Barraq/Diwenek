import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signInAnonymously();
  Future<Either<Failure, void>> signOut();
  Stream<UserEntity?> get authStateChanges;
}
