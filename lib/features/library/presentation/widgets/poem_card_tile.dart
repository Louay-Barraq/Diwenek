import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../editor/presentation/widgets/poem_card_preview.dart';
import '../../domain/entities/poem_card_entity.dart';

/// A card thumbnail that opens the card's detail page.
class PoemCardTile extends StatelessWidget {
  const PoemCardTile({super.key, required this.card, this.onLongPress});

  final PoemCardEntity card;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final poet = card.poetName?.trim();
    return Semantics(
      button: true,
      label: 'بطاقة${poet == null || poet.isEmpty ? '' : ' من شعر $poet'}',
      child: GestureDetector(
        onTap: () => context.push(Routes.card(card.id)),
        onLongPress: onLongPress,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4, offset: const Offset(0, 1))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: PoemCardPreview.fromCard(card, rounded: false),
          ),
        ),
      ),
    );
  }
}
