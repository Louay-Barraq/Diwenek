import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/home/domain/daily_verse.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final cards = [
    testCard(id: 'b', verses: const [Verse(sadr: 'ب١', ajuz: 'ب٢'), Verse(sadr: 'ج١', ajuz: 'ج٢')]),
    testCard(id: 'a', verses: const [Verse(sadr: 'أ١', ajuz: 'أ٢')], poet: ' المتنبي '),
  ];

  test('returns null for an empty library', () {
    expect(pickDailyVerse(const [], DateTime(2026, 12, 10)), isNull);
    expect(pickDailyVerse([testCard(verses: const [])], DateTime(2026, 12, 10)), isNull);
  });

  test('is stable within a day and cycles through every verse', () {
    final morning = pickDailyVerse(cards, DateTime(2026, 12, 10, 8));
    final night = pickDailyVerse(cards, DateTime(2026, 12, 10, 23));
    expect(morning!.verse, night!.verse);

    final seen = {for (var d = 0; d < 3; d++) pickDailyVerse(cards, DateTime(2026, 12, 10 + d))!.verse.sadr};
    expect(seen, {'أ١', 'ب١', 'ج١'});
  });

  test('does not depend on the order cards arrive in', () {
    final day = DateTime(2026, 12, 11);
    expect(pickDailyVerse(cards, day)!.verse, pickDailyVerse(cards.reversed.toList(), day)!.verse);
  });

  test('carries the trimmed poet, collection name and share text', () {
    final collections = [
      CollectionEntity(id: 'k', uid: 'u1', name: 'الحكمة', cardIds: const ['a'], createdAt: DateTime(2026)),
    ];
    // Find a day that lands on card "a".
    var day = DateTime(2026, 12, 10);
    while (pickDailyVerse(cards, day)!.cardId != 'a') {
      day = day.add(const Duration(days: 1));
    }
    final verse = pickDailyVerse(cards, day, collections: collections)!;
    expect(verse.poet, 'المتنبي');
    expect(verse.collectionName, 'الحكمة');
    expect(verse.shareText, 'أ١\nأ٢\n— المتنبي');
  });
}
