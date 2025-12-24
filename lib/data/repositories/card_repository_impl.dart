import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/card_entity.dart';
import '../../../domain/repositories/card_repository.dart';
import '../datasources/mock_card_datasource.dart';

class CardRepositoryImpl implements CardRepository {
  final CardDataSource remoteDataSource;

  CardRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, CardEntity>> getCardById(String id) async {
    try {
      final card = await remoteDataSource.getCardById(id);
      return Right(card);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CardEntity>>> getAllCards() async {
    try {
      final cards = await remoteDataSource.getAllCards();
      return Right(cards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CardEntity>>> getCardsByPoemId(String poemId) async {
    try {
      final cards = await remoteDataSource.getCardsByPoemId(poemId);
      return Right(cards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CardEntity>>> getCardsByCollectionId(String collectionId) async {
    try {
      final cards = await remoteDataSource.getCardsByCollectionId(collectionId);
      return Right(cards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createCard(CardEntity card) async {
    try {
      await remoteDataSource.createCard(card);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCard(CardEntity card) async {
    try {
      await remoteDataSource.updateCard(card);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCard(String id) async {
    try {
      await remoteDataSource.deleteCard(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
