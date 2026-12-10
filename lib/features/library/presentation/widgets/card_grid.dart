import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../domain/entities/poem_card_entity.dart';
import 'poem_card_tile.dart';

/// Two-column grid of card thumbnails, as a sliver.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.cards, this.onLongPress});

  final List<PoemCardEntity> cards;
  final void Function(PoemCardEntity card)? onLongPress;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: cards.length,
      itemBuilder: (context, i) {
        final card = cards[i];
        return FadeInEntry(
          delay: Duration(milliseconds: 40 * i.clamp(0, 10)),
          offset: 12,
          child: Center(
            child: PoemCardTile(card: card, onLongPress: onLongPress == null ? null : () => onLongPress!(card)),
          ),
        );
      },
    );
  }
}
