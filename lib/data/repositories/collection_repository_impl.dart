import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart'; // Import central Failure
import '../../../domain/entities/collection_entity.dart';
import '../../../domain/repositories/collection_repository.dart';
import '../datasources/mock_collection_datasource.dart';

class CollectionRepositoryImpl implements CollectionRepository {
  final CollectionDataSource remoteDataSource;

  CollectionRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, CollectionEntity>> getCollectionById(String id) async {
    try {
      final collection = await remoteDataSource.getCollectionById(id);
      return Right(collection);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CollectionEntity>>> getAllCollections() async {
    try {
      final collections = await remoteDataSource.getAllCollections();
      return Right(collections);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createCollection(CollectionEntity collection) async {
    try {
      await remoteDataSource.createCollection(collection);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCollection(CollectionEntity collection) async {
    try {
      await remoteDataSource.updateCollection(collection);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCollection(String id) async {
    try {
      await remoteDataSource.deleteCollection(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}