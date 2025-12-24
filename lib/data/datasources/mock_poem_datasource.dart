import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart'; // Need to add uuid package
import '../../../domain/entities/poem_entity.dart';

// Mock data store
final Map<String, PoemEntity> _poemsDb = {
  'poem1': const PoemEntity(id: 'poem1', text: 'ألا ليت الشباب يعود يوماً\nفأخبره بما فعل المشيب', author: 'أبو العتاهية'),
  'poem2': const PoemEntity(id: 'poem2', text: 'وما نيل المطالب بالتمني\nولكن تؤخذ الدنيا غلابا', author: 'المتنبي'),
  'poem3': const PoemEntity(id: 'poem3', text: 'إذا الشعب يوماً أراد الحياة\nفلا بد أن يستجيب القدر', author: 'أبو القاسم الشابي'),
  'poem4': const PoemEntity(id: 'poem4', text: 'على قدر أهل العزم تأتي العزائم\nوتأتي على قدر الكرام المكارم', author: 'المتنبي'),
};

abstract class PoemDataSource {
  Future<PoemEntity> getPoemById(String id);
  Future<List<PoemEntity>> getAllPoems();
  Future<void> createPoem(PoemEntity poem);
  Future<void> updatePoem(PoemEntity poem);
  Future<void> deletePoem(String id);
}

class MockPoemDataSource implements PoemDataSource {
  final _random = Random();
  final _uuid = const Uuid();

  @override
  Future<PoemEntity> getPoemById(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200)); // Simulate network delay
    final poem = _poemsDb[id];
    if (poem == null) {
      throw Exception('Poem not found');
    }
    return poem;
  }

  @override
  Future<List<PoemEntity>> getAllPoems() async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(800) + 300));
    return _poemsDb.values.toList();
  }

  @override
  Future<void> createPoem(PoemEntity poem) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    final newPoem = poem.copyWith(id: _uuid.v4()); // Assign a new ID
    _poemsDb[newPoem.id] = newPoem;
  }

  @override
  Future<void> updatePoem(PoemEntity poem) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_poemsDb.containsKey(poem.id)) {
      throw Exception('Poem not found for update');
    }
    _poemsDb[poem.id] = poem;
  }

  @override
  Future<void> deletePoem(String id) async {
    await Future.delayed(Duration(milliseconds: _random.nextInt(500) + 200));
    if (!_poemsDb.containsKey(id)) {
      throw Exception('Poem not found for deletion');
    }
    _poemsDb.remove(id);
  }
}

// Add copyWith method to PoemEntity for easy updates
extension PoemEntityCopyWith on PoemEntity {
  PoemEntity copyWith({
    String? id,
    String? text,
    String? author,
  }) {
    return PoemEntity(
      id: id ?? this.id,
      text: text ?? this.text,
      author: author ?? this.author,
    );
  }
}
