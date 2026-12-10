import 'package:flutter/material.dart';

import '../../../../../config/theme/app_tokens.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../domain/card_style.dart';
import 'design_controls.dart';

/// Background and text colours.
class ColorsPanel extends StatelessWidget {
  const ColorsPanel({super.key, required this.style, required this.onChanged});

  final CardStyle style;
  final ValueChanged<CardStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget row(List<Color> colors, Color selected, String kind, ValueChanged<Color> onTap) => Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (var i = 0; i < colors.length; i++)
              ColorSwatchButton(
                color: colors[i],
                selected: colors[i].toARGB32() == selected.toARGB32(),
                label: '$kind ${i + 1}',
                onTap: () => onTap(colors[i]),
              ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PanelLabel('الخلفية'),
        row(CardColors.backgrounds, style.background, 'خلفية', (c) => onChanged(style.withBackground(c))),
        const SizedBox(height: AppSpacing.lg),
        const PanelLabel('لون النص'),
        row(CardColors.textColors, style.textColor, 'لون النص', (c) => onChanged(style.copyWith(textColor: c))),
      ],
    );
  }
}
