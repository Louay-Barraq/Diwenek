import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/collection_entity.dart';

abstract class CollectionRepository {
  Future<Either<Failure, CollectionEntity>> getCollectionById(String id);
  Future<Either<Failure, List<CollectionEntity>>> getAllCollections();
  Future<Either<Failure, void>> createCollection(CollectionEntity collection);
  Future<Either<Failure, void>> updateCollection(CollectionEntity collection);
  Future<Either<Failure, void>> deleteCollection(String id);
}
