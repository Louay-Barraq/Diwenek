import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/poem_entity.dart';

abstract class PoemRepository {
  Future<Either<Failure, PoemEntity>> getPoemById(String id);
  Future<Either<Failure, List<PoemEntity>>> getAllPoems();
  Future<Either<Failure, void>> createPoem(PoemEntity poem);
  Future<Either<Failure, void>> updatePoem(PoemEntity poem);
  Future<Either<Failure, void>> deletePoem(String id);
}
