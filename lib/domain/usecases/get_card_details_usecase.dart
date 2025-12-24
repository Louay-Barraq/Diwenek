import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart'; // Import central Failure
import '../entities/card_details.dart';
import '../repositories/card_repository.dart';
import '../repositories/poem_repository.dart';

class GetCardDetailsUseCase {
  final CardRepository cardRepository;
  final PoemRepository poemRepository;

  GetCardDetailsUseCase(this.cardRepository, this.poemRepository);

  Future<Either<Failure, List<CardDetails>>> call() async {
    // 1. Get All Cards
    final cardsResult = await cardRepository.getAllCards();
    
    return cardsResult.fold(
      (failure) => Left(failure), // Pass the Failure object directly
      (cards) async {
        List<CardDetails> detailsList = [];
        
        for (var card in cards) {
          // 2. Get Poem for each Card
          final poemResult = await poemRepository.getPoemById(card.poemId);
          
          final details = poemResult.fold(
            (failure) => null, // Skip if poem not found (or handle error)
            (poem) => CardDetails(card: card, poem: poem),
          );
          
          if (details != null) {
            detailsList.add(details);
          }
        }
        return Right(detailsList);
      },
    );
  }
}
