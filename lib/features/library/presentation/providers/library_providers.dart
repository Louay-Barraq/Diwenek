import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/library_repository.dart';
import '../../domain/entities/collection_entity.dart';
import '../../domain/entities/poem_card_entity.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) => LibraryRepository());

final userCardsProvider = StreamProvider<List<PoemCardEntity>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(libraryRepositoryProvider).watchCards(uid);
});

final userCollectionsProvider = StreamProvider<List<CollectionEntity>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(libraryRepositoryProvider).watchCollections(uid);
});

/// Live lookup of a single collection (so detail pages reflect edits).
final collectionByIdProvider = Provider.family<CollectionEntity?, String>((ref, id) {
  final list = ref.watch(userCollectionsProvider).value ?? const [];
  for (final c in list) {
    if (c.id == id) return c;
  }
  return null;
});

/// Live lookup of a single card.
final cardByIdProvider = Provider.family<PoemCardEntity?, String>((ref, id) {
  final list = ref.watch(userCardsProvider).value ?? const [];
  for (final c in list) {
    if (c.id == id) return c;
  }
  return null;
});
