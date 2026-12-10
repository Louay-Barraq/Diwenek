import 'package:diwenek/core/utils/arabic_plural.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cards agree with the number', () {
    expect(cardCountLabel(0), 'لا بطاقات');
    expect(cardCountLabel(1), 'بطاقة واحدة');
    expect(cardCountLabel(2), 'بطاقتان');
    expect(cardCountLabel(3), '3 بطاقات');
    expect(cardCountLabel(10), '10 بطاقات');
    expect(cardCountLabel(11), '11 بطاقة');
    expect(cardCountLabel(0, zero: 'فارغة'), 'فارغة');
  });

  test('collections agree with the number', () {
    expect(collectionCountLabel(2), 'مجموعتان');
    expect(collectionCountLabel(25), '25 مجموعة');
  });
}
