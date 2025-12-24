import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/collection_entity.dart';

// Mock data store
final Map<String, CollectionEntity> _collectionsDb = {
  'collection1': CollectionEntity(
    id: 'collection1',
    name: 'شعر الحب',
    cardIds: ['card1'],
    createdAt: DateTime(2023, 1, 1),
  ),
  'collection2': CollectionEntity(
    id: 'collection2',
    name: 'حكم وأمثال',
    cardIds: ['card2'],
    createdAt: DateTime(2023, 2, 1),
  ),
  'collection3': CollectionEntity(
    id: 'collection3',
    name: 'الشعر الجاهلي',
    cardIds: ['card3'],
    createdAt: DateTime(2023, 3, 1),
  ),
  'collection4': CollectionEntity(
    id: 'collection4',
    name: 'مختاراتي',
    cardIds: ['card4'],
    createdAt: DateTime(2023, 4, 1),
  ),
};

abstract class CollectionDataSource {
  Future<CollectionEntity> getCollectionById(String id);
  Future<List<CollectionEntity>> getAllCollections();
  Future<void> createCollection(CollectionEntity collection);
  Future<void> updateCollection(CollectionEntity collection);
  Future<void> deleteCollection(String id);
}

class MockCollectionDataSource implements CollectionDataSource {
  final _random = Random();
  final _uuid = const Uuid();

  @override
  Future<CollectionEntity> getCollectionById(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final collection = _collectionsDb[id];
    if (collection == null) {
      throw Exception('Collection not found');
    }
    return collection;
  }

  @override
  Future<List<CollectionEntity>> getAllCollections() async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(800) + 300));
    return _collectionsDb.values.toList();
  }

  @override
  Future<void> createCollection(CollectionEntity collection) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final newCollection = collection.copyWith(id: _uuid.v4());
    _collectionsDb[newCollection.id] = newCollection;
  }

  @override
  Future<void> updateCollection(CollectionEntity collection) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_collectionsDb.containsKey(collection.id)) {
      throw Exception('Collection not found for update');
    }
    _collectionsDb[collection.id] = collection;
  }

  @override
  Future<void> deleteCollection(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_collectionsDb.containsKey(id)) {
      throw Exception('Collection not found for deletion');
    }
    _collectionsDb.remove(id);
  }
}

// Add copyWith method to CollectionEntity
extension CollectionEntityCopyWith on CollectionEntity {
  CollectionEntity copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? cardIds,
    DateTime? createdAt,
  }) {
    return CollectionEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      cardIds: cardIds ?? this.cardIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
