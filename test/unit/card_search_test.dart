import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/library/domain/card_search.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final imru = testCard(
    id: 'imru',
    verses: const [Verse(sadr: 'قِفا نَبْكِ مِن ذِكرى حَبيبٍ ومَنزِلِ', ajuz: 'بِسِقطِ اللِّوى بَينَ الدَّخولِ فَحَومَلِ')],
    poet: 'امرؤ القيس',
  );
  final mutanabbi = testCard(
    id: 'mut',
    verses: const [Verse(sadr: 'الخيلُ والليلُ والبيداءُ تعرفُني', ajuz: 'والسيفُ والرمحُ والقرطاسُ والقلمُ')],
    poet: 'المتنبي',
  );
  final cards = [imru, mutanabbi];

  test('normalizeArabic drops diacritics and unifies letter forms', () {
    expect(normalizeArabic('قِفا نَبْكِ'), 'قفا نبك');
    expect(normalizeArabic('إلى أدبي آمنة'), 'الي ادبي امنه');
    expect(normalizeArabic('شعـــر'), 'شعر');
  });

  test('an empty query returns every card', () {
    expect(searchCards(cards, '  '), cards);
  });

  test('matches verses without diacritics and poets by name', () {
    expect(searchCards(cards, 'قفا نبك'), [imru]);
    expect(searchCards(cards, 'المتنبي'), [mutanabbi]);
    expect(searchCards(cards, 'القرطاس القلم'), [mutanabbi]);
  });

  test('requires every term to match', () {
    expect(searchCards(cards, 'السيف حبيب'), isEmpty);
  });
}
