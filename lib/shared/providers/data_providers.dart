import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/entities/collection_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_card_details_usecase.dart';
import 'repository_providers.dart';

// Use Cases
final getCardDetailsUseCaseProvider = Provider<GetCardDetailsUseCase>((ref) {
  return GetCardDetailsUseCase(
    ref.watch(cardRepositoryProvider),
    ref.watch(poemRepositoryProvider),
  );
});

// My Cards (Combined Data)
final allCardDetailsProvider = FutureProvider<List<CardDetails>>((ref) async {
  final useCase = ref.watch(getCardDetailsUseCaseProvider);
  final result = await useCase();
  return result.fold(
    (errorMessage) => throw Exception(errorMessage),
    (details) => details,
  );
});

// Deprecated: Raw Cards Provider (kept if needed elsewhere, but mainly replaced)
final allCardsProvider = FutureProvider<List<CardEntity>>((ref) async {
  final repository = ref.watch(cardRepositoryProvider);
  final result = await repository.getAllCards();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (cards) => cards,
  );
});

// My Collections
final allCollectionsProvider = FutureProvider<List<CollectionEntity>>((ref) async {
  final repository = ref.watch(collectionRepositoryProvider);
  final result = await repository.getAllCollections();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (collections) => collections,
  );
});

// User Profile (Mock User ID 'user1')
final userProfileProvider = FutureProvider<UserEntity>((ref) async {
  final repository = ref.watch(userRepositoryProvider);
  final result = await repository.getUserProfile('user1');
  return result.fold(
    (failure) => throw Exception(failure.message),
    (user) => user,
  );
});
