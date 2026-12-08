import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Verse', () {
    test('fromJson trims and tolerates missing fields', () {
      final v = Verse.fromJson({'sadr': '  الخيلُ والليلُ  ', 'ajuz': null});
      expect(v.sadr, 'الخيلُ والليلُ');
      expect(v.ajuz, '');
      expect(v.isEmpty, isFalse);
    });

    test('round-trips through json', () {
      const v = Verse(sadr: 'صدر', ajuz: 'عجز');
      expect(Verse.fromJson(v.toJson()), v);
    });
  });

  group('PoemEntity.fromJson', () {
    test('drops empty verses and blank metadata', () {
      final poem = PoemEntity.fromJson({
        'verses': [
          {'sadr': 'أ', 'ajuz': 'ب'},
          {'sadr': ' ', 'ajuz': ''},
          'not a map',
        ],
        'title': '   ',
        'poet': ' المتنبي ',
      }, source: PoemSource.image);
      expect(poem.verses, const [Verse(sadr: 'أ', ajuz: 'ب')]);
      expect(poem.title, isNull);
      expect(poem.poet, 'المتنبي');
      expect(poem.source, PoemSource.image);
    });

    test('handles a response with no verses', () {
      expect(PoemEntity.fromJson(const {}).verses, isEmpty);
    });
  });
}
