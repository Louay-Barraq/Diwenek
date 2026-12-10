import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/poem_entity.dart';
import '../../domain/uncertain_words.dart';

@immutable
class PoemEditorState {
  final List<Verse> verses;
  final String? title;
  final String? poet;

  /// AI-flagged words the user has not yet confirmed.
  final Set<String> uncertainWords;

  const PoemEditorState({required this.verses, this.title, this.poet, this.uncertainWords = const {}});

  PoemEditorState copyWith({List<Verse>? verses, String? title, String? poet, Set<String>? uncertainWords}) {
    return PoemEditorState(
      verses: verses ?? this.verses,
      title: title ?? this.title,
      poet: poet ?? this.poet,
      uncertainWords: uncertainWords ?? this.uncertainWords,
    );
  }

  /// Flagged words still present in the verses.
  int get flaggedCount => {for (final v in verses) ...flaggedWordsIn(v, uncertainWords)}.length;

  PoemEntity toPoem() => PoemEntity(
        verses: verses.where((v) => !v.isEmpty).toList(),
        title: (title?.trim().isEmpty ?? true) ? null : title!.trim(),
        poet: (poet?.trim().isEmpty ?? true) ? null : poet!.trim(),
      );
}

class PoemEditorNotifier extends Notifier<PoemEditorState> {
  @override
  PoemEditorState build() => const PoemEditorState(verses: []);

  void initializeWithPoem(PoemEntity poem) {
    state = PoemEditorState(
      verses: poem.verses.isEmpty ? const [Verse(sadr: '', ajuz: '')] : List.of(poem.verses),
      title: poem.title,
      poet: poem.poet,
      uncertainWords: poem.uncertainWords,
    );
  }

  /// The user checked [word] and it is correct.
  void confirmWord(String word) =>
      state = state.copyWith(uncertainWords: {...state.uncertainWords}..remove(word));

  void updateVerse(int index, String sadr, String ajuz) {
    if (index < 0 || index >= state.verses.length) return;
    final list = List.of(state.verses)..[index] = Verse(sadr: sadr, ajuz: ajuz);
    state = state.copyWith(verses: list);
  }

  void addVerse({String sadr = '', String ajuz = ''}) {
    state = state.copyWith(verses: [...state.verses, Verse(sadr: sadr, ajuz: ajuz)]);
  }

  void deleteVerse(int index) {
    if (index < 0 || index >= state.verses.length) return;
    state = state.copyWith(verses: List.of(state.verses)..removeAt(index));
  }

  void moveVerse(int from, int to) {
    final list = List.of(state.verses);
    final v = list.removeAt(from);
    list.insert(to.clamp(0, list.length), v);
    state = state.copyWith(verses: list);
  }

  void updateTitle(String title) => state = state.copyWith(title: title);
  void updatePoet(String poet) => state = state.copyWith(poet: poet);
}

final poemEditorProvider =
    NotifierProvider.autoDispose<PoemEditorNotifier, PoemEditorState>(PoemEditorNotifier.new);
