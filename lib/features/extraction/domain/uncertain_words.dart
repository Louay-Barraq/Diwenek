import 'entities/poem_entity.dart';

final _wordSplitter = RegExp(r'[\s،,.؛;:!؟?«»"()\-]+');

/// The words of [verse] that the AI flagged as uncertain, in reading order.
/// A flag disappears as soon as the user edits the word away.
List<String> flaggedWordsIn(Verse verse, Set<String> uncertain) {
  if (uncertain.isEmpty) return const [];
  final found = <String>[];
  for (final word in '${verse.sadr} ${verse.ajuz}'.split(_wordSplitter)) {
    if (word.isNotEmpty && uncertain.contains(word) && !found.contains(word)) found.add(word);
  }
  return found;
}
