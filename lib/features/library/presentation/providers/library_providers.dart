import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/library_repository.dart';
import '../../domain/card_search.dart';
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

/// Which half of the Library tab is showing.
enum LibraryView { cards, collections }

class LibraryViewNotifier extends Notifier<LibraryView> {
  @override
  LibraryView build() => LibraryView.cards;

  void show(LibraryView view) => state = view;
}

final libraryViewProvider = NotifierProvider<LibraryViewNotifier, LibraryView>(LibraryViewNotifier.new);

class LibraryQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;
}

final libraryQueryProvider = NotifierProvider<LibraryQueryNotifier, String>(LibraryQueryNotifier.new);

/// Cards matching the Library search field.
final filteredCardsProvider = Provider<AsyncValue<List<PoemCardEntity>>>((ref) {
  final query = ref.watch(libraryQueryProvider);
  return ref.watch(userCardsProvider).whenData((cards) => searchCards(cards, query));
});
