import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diwenek/core/utils/date_parsing.dart';
import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime.utc(2026, 12, 8, 10, 30);

  PoemCardEntity card() => PoemCardEntity(
        id: 'c1',
        uid: 'u1',
        poemText: 'صدر   عجز',
        verses: const [Verse(sadr: 'صدر', ajuz: 'عجز')],
        fontName: 'أميري',
        fontSize: 24,
        backgroundColorValue: 0xFFF7F2E7,
        textColorValue: 0xFF13235B,
        aspectRatio: 0.8,
        enableSmartLayout: true,
        isBold: false,
        lineSpacing: 1.6,
        createdAt: created,
        poetName: 'المتنبي',
        showPoet: true,
      );

  group('parseFirestoreDate', () {
    test('reads Timestamps, DateTimes and legacy ISO strings', () {
      expect(parseFirestoreDate(Timestamp.fromDate(created)).toUtc(), created);
      expect(parseFirestoreDate(created), created);
      expect(parseFirestoreDate('2026-12-08T10:30:00.000Z'), created);
    });

    test('falls back to now for garbage', () {
      final before = DateTime.now().subtract(const Duration(seconds: 1));
      expect(parseFirestoreDate('nope').isAfter(before), isTrue);
      expect(parseFirestoreDate(null).isAfter(before), isTrue);
    });
  });

  group('PoemCardEntity', () {
    test('stores createdAt as a Timestamp and round-trips', () {
      final map = card().toMap();
      expect(map['createdAt'], isA<Timestamp>());
      expect(PoemCardEntity.fromMap(map), card());
    });

    test('reads legacy documents with ISO dates and no verses', () {
      final legacy = PoemCardEntity.fromMap({
        'id': 'old',
        'uid': 'u1',
        'poemText': 'سطر قديم',
        'createdAt': '2025-01-01T00:00:00.000',
      });
      expect(legacy.verses, isEmpty);
      expect(legacy.fontName, 'أميري');
      expect(legacy.createdAt.year, 2025);
      expect(legacy.showPoet, isFalse);
    });
  });

  group('CollectionEntity', () {
    test('round-trips and copyWith keeps identity', () {
      final c = CollectionEntity(
        id: 'k1',
        uid: 'u1',
        name: 'الحكمة',
        cardIds: const ['c1'],
        createdAt: created,
        colorValue: 0xFF13235B,
      );
      final back = CollectionEntity.fromMap(c.toMap());
      expect(back.name, 'الحكمة');
      expect(back.cardIds, ['c1']);
      expect(back.createdAt.toUtc(), created);
      final renamed = c.copyWith(name: 'الغزل');
      expect(renamed.id, c.id);
      expect(renamed.name, 'الغزل');
      expect(renamed.colorValue, c.colorValue);
    });
  });
}
