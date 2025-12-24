import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart'; // Import central Failure
import '../../../domain/entities/poem_entity.dart';
import '../../../domain/repositories/poem_repository.dart';
import '../datasources/mock_poem_datasource.dart';

class PoemRepositoryImpl implements PoemRepository {
  final PoemDataSource remoteDataSource;

  PoemRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, PoemEntity>> getPoemById(String id) async {
    try {
      final poem = await remoteDataSource.getPoemById(id);
      return Right(poem);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PoemEntity>>> getAllPoems() async {
    try {
      final poems = await remoteDataSource.getAllPoems();
      return Right(poems);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createPoem(PoemEntity poem) async {
    try {
      await remoteDataSource.createPoem(poem);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePoem(PoemEntity poem) async {
    try {
      await remoteDataSource.updatePoem(poem);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePoem(String id) async {
    try {
      await remoteDataSource.deletePoem(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
