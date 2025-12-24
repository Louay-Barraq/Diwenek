import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/repositories/collection_repository.dart';
import '../../domain/repositories/poem_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../data/datasources/mock_card_datasource.dart';
import '../../data/datasources/mock_collection_datasource.dart';
import '../../data/datasources/mock_poem_datasource.dart';
import '../../data/datasources/mock_user_datasource.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../data/repositories/collection_repository_impl.dart';
import '../../data/repositories/poem_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';

// Data sources providers
final mockPoemDataSourceProvider = Provider<PoemDataSource>((ref) {
  return MockPoemDataSource();
});

final mockCardDataSourceProvider = Provider<CardDataSource>((ref) {
  return MockCardDataSource();
});

final mockCollectionDataSourceProvider = Provider<CollectionDataSource>((ref) {
  return MockCollectionDataSource();
});

final mockUserDataSourceProvider = Provider<UserDataSource>((ref) {
  return MockUserDataSource();
});

// Repository providers
final poemRepositoryProvider = Provider<PoemRepository>((ref) {
  return PoemRepositoryImpl(ref.watch(mockPoemDataSourceProvider));
});

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepositoryImpl(ref.watch(mockCardDataSourceProvider));
});

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepositoryImpl(ref.watch(mockCollectionDataSourceProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(mockUserDataSourceProvider));
});
