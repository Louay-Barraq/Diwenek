import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../editor/presentation/widgets/poem_card_preview.dart';
import '../../domain/entities/poem_card_entity.dart';

/// Two-column grid of card thumbnails that open the detail page.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.cards, this.onLongPress, this.padding});
  final List<PoemCardEntity> cards;
  final void Function(PoemCardEntity card)? onLongPress;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: cards.length,
      itemBuilder: (context, i) {
        final card = cards[i];
        return FadeInEntry(
          delay: Duration(milliseconds: 40 * i.clamp(0, 10)),
          offset: 12,
          child: GestureDetector(
            onTap: () => context.push(Routes.card(card.id)),
            onLongPress: onLongPress == null ? null : () => onLongPress!(card),
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: PoemCardPreview.fromCard(card),
              ),
            ),
          ),
        );
      },
    );
  }
}
