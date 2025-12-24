import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/card_entity.dart';

abstract class CardRepository {
  Future<Either<Failure, CardEntity>> getCardById(String id);
  Future<Either<Failure, List<CardEntity>>> getAllCards();
  Future<Either<Failure, List<CardEntity>>> getCardsByPoemId(String poemId);
  Future<Either<Failure, List<CardEntity>>> getCardsByCollectionId(String collectionId);
  Future<Either<Failure, void>> createCard(CardEntity card);
  Future<Either<Failure, void>> updateCard(CardEntity card);
  Future<Either<Failure, void>> deleteCard(String id);
}
