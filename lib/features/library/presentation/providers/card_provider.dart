import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import 'package:diwenek/features/library/data/repositories/poem_card_repository.dart';

final poemCardRepositoryProvider = Provider<PoemCardRepository>((ref) {
  return PoemCardRepository();
});

final userCardsProvider = StreamProvider<List<PoemCardEntity>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  
  return ref.watch(poemCardRepositoryProvider).getUserCards(user.uid);
});
