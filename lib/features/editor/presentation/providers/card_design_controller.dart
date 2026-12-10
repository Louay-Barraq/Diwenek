import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../extraction/domain/entities/poem_entity.dart';
import '../../../library/domain/entities/poem_card_entity.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../domain/card_style.dart';
import '../widgets/poem_card_preview.dart';

/// What the designer opens with: a new poem, or an existing card to edit.
typedef CardDesignInput = ({PoemEntity? poem, String? existingCardId});

/// The designer's panels.
enum DesignPanel {
  font('الخط'),
  colors('الألوان'),
  size('المقاس');

  const DesignPanel(this.label);
  final String label;
}

@immutable
class CardDesignState {
  const CardDesignState({
    required this.verses,
    required this.style,
    this.poet,
    this.existingCardId,
    this.createdAt,
    this.panel = DesignPanel.font,
    this.saving = false,
  });

  final List<Verse> verses;
  final CardStyle style;
  final String? poet;
  final String? existingCardId;
  final DateTime? createdAt;
  final DesignPanel panel;
  final bool saving;

  bool get isEditing => existingCardId != null;
  bool get hasPoet => poet?.trim().isNotEmpty ?? false;

  CardDesignState copyWith({CardStyle? style, DesignPanel? panel, bool? saving}) => CardDesignState(
        verses: verses,
        style: style ?? this.style,
        poet: poet,
        existingCardId: existingCardId,
        createdAt: createdAt,
        panel: panel ?? this.panel,
        saving: saving ?? this.saving,
      );

  /// The card as it would be saved for [uid].
  PoemCardEntity toCard({required String uid, required String id, required DateTime now}) => PoemCardEntity(
        id: id,
        uid: uid,
        poemText: verses.map((v) => v.ajuz.isEmpty ? v.sadr : '${v.sadr}   ${v.ajuz}').join('\n'),
        verses: verses,
        fontName: style.fontId,
        fontSize: style.fontSize,
        backgroundColorValue: style.background.toARGB32(),
        textColorValue: style.textColor.toARGB32(),
        aspectRatio: style.ratio.value,
        enableSmartLayout: style.smartLayout,
        isBold: style.bold,
        lineSpacing: style.lineSpacing,
        createdAt: createdAt ?? now,
        poetName: poet,
        showPoet: style.showPoet && hasPoet,
      );
}

class CardDesignController extends Notifier<CardDesignState> {
  CardDesignController(this.input);
  final CardDesignInput input;

  @override
  CardDesignState build() {
    final existing = input.existingCardId == null ? null : ref.read(cardByIdProvider(input.existingCardId!));
    if (existing != null) {
      return CardDesignState(
        verses: existing.verses.isNotEmpty ? existing.verses : PoemCardPreview.versesFromText(existing.poemText),
        style: CardStyle.fromCard(existing),
        poet: existing.poetName,
        existingCardId: existing.id,
        createdAt: existing.createdAt,
      );
    }
    final poem = input.poem ?? const PoemEntity(verses: []);
    return CardDesignState(
      verses: poem.verses,
      poet: poem.poet,
      style: CardStyle.forNewPoem(verseCount: poem.verses.length, hasPoet: poem.poet != null),
    );
  }

  void showPanel(DesignPanel panel) => state = state.copyWith(panel: panel);

  void updateStyle(CardStyle Function(CardStyle style) change) => state = state.copyWith(style: change(state.style));

  /// Saves the card and returns it, or throws.
  Future<PoemCardEntity> save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) throw StateError('Not signed in');
    state = state.copyWith(saving: true);
    try {
      final card = state.toCard(uid: uid, id: state.existingCardId ?? const Uuid().v4(), now: DateTime.now());
      await ref.read(libraryRepositoryProvider).saveCard(card);
      return card;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}

final cardDesignControllerProvider =
    NotifierProvider.autoDispose.family<CardDesignController, CardDesignState, CardDesignInput>(
  CardDesignController.new,
);
