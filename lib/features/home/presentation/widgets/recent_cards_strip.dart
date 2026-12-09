import 'package:flutter/material.dart';

import '../../../library/domain/entities/poem_card_entity.dart';
import '../../../library/presentation/widgets/poem_card_tile.dart';

/// Horizontal strip of the latest cards.
class RecentCardsStrip extends StatelessWidget {
  const RecentCardsStrip({super.key, required this.cards});

  final List<PoemCardEntity> cards;

  static const _height = 168.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => SizedBox(height: _height, child: PoemCardTile(card: cards[i])),
      ),
    );
  }
}
