import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import 'package:diwenek/features/library/data/repositories/collection_repository.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepository();
});

final userCollectionsProvider = StreamProvider<List<CollectionEntity>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  
  return ref.watch(collectionRepositoryProvider).getUserCollections(user.uid);
});
