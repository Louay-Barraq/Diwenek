import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/poem_entity.dart';

// State for the poem editor
class PoemEditorState {
  final List<Verse> verses;
  final String? title;
  final String? poet;

  const PoemEditorState({
    required this.verses,
    this.title,
    this.poet,
  });

  PoemEditorState copyWith({
    List<Verse>? verses,
    String? title,
    String? poet,
  }) {
    return PoemEditorState(
      verses: verses ?? this.verses,
      title: title ?? this.title,
      poet: poet ?? this.poet,
    );
  }
}

// Provider for poem editing
final poemEditorProvider = StateNotifierProvider.autoDispose<PoemEditorNotifier, PoemEditorState>((ref) {
  return PoemEditorNotifier();
});

class PoemEditorNotifier extends StateNotifier<PoemEditorState> {
  PoemEditorNotifier() : super(const PoemEditorState(verses: []));

  // Initialize with a poem
  void initializeWithPoem(PoemEntity poem) {
    state = PoemEditorState(
      verses: List.from(poem.verses),
      title: poem.title,
      poet: poem.poet,
    );
  }

  // Update a specific verse
  void updateVerse(int index, String sadr, String ajuz) {
    if (index < 0 || index >= state.verses.length) return;
    
    final updatedVerses = List<Verse>.from(state.verses);
    updatedVerses[index] = Verse(sadr: sadr, ajuz: ajuz);
    state = state.copyWith(verses: updatedVerses);
  }

  // Add a new verse
  void addVerse({String sadr = '', String ajuz = ''}) {
    final updatedVerses = List<Verse>.from(state.verses)
      ..add(Verse(sadr: sadr, ajuz: ajuz));
    state = state.copyWith(verses: updatedVerses);
  }

  // Delete a verse
  void deleteVerse(int index) {
    if (index < 0 || index >= state.verses.length) return;
    
    final updatedVerses = List<Verse>.from(state.verses)..removeAt(index);
    state = state.copyWith(verses: updatedVerses);
  }

  // Update title
  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  // Update poet
  void updatePoet(String poet) {
    state = state.copyWith(poet: poet);
  }

  // Get formatted poem text for card customization
  String getFormattedPoem() {
    return state.verses.map((v) => '${v.sadr}   ${v.ajuz}').join('\n');
  }
}
