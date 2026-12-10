import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/extraction/domain/uncertain_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const verse = Verse(sadr: 'وما نيلُ المطالبِ بالتمنّي', ajuz: 'ولكن تُؤخذُ الدنيا غِلابا');

  test('finds flagged words in reading order, once each', () {
    expect(flaggedWordsIn(verse, {'غِلابا', 'المطالبِ'}), ['المطالبِ', 'غِلابا']);
    expect(flaggedWordsIn(const Verse(sadr: 'قمر قمر', ajuz: ''), {'قمر'}), ['قمر']);
  });

  test('ignores words that are no longer in the verse', () {
    expect(flaggedWordsIn(verse, {'السيف'}), isEmpty);
    expect(flaggedWordsIn(verse, const {}), isEmpty);
  });

  test('matches words next to punctuation', () {
    expect(flaggedWordsIn(const Verse(sadr: 'أيا ليلُ، طُل', ajuz: '«غدًا»'), {'ليلُ', 'غدًا'}), ['ليلُ', 'غدًا']);
  });

  test('PoemEntity reads the uncertain list from the AI response', () {
    final poem = PoemEntity.fromJson({
      'verses': [verse.toJson()],
      'uncertain': [' غِلابا ', '', 7],
    });
    expect(poem.uncertainWords, {'غِلابا'});
    expect(PoemEntity.fromJson({'verses': []}).uncertainWords, isEmpty);
  });
}
