import 'package:flutter/material.dart';

import '../../../../../config/theme/app_tokens.dart';
import '../../../../../config/theme/theme_context.dart';
import '../../../../../core/constants/app_fonts.dart';
import '../../../../../shared/widgets/ui/ui.dart';
import '../../../domain/card_style.dart';
import 'design_controls.dart';

/// Typeface, size and weight.
class FontPanel extends StatelessWidget {
  const FontPanel({super.key, required this.style, required this.isPro, required this.onChanged, required this.onLocked});

  final CardStyle style;
  final bool isPro;
  final ValueChanged<CardStyle> onChanged;

  /// Called when a free user taps a Pro font.
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CardFont.all.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final font = CardFont.all[i];
              final selected = font.id == style.fontId;
              final locked = font.isPro && !isPro;
              return Semantics(
                button: true,
                selected: selected,
                label: 'خط ${font.id}${locked ? '، متاح في برو' : ''}',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: locked ? onLocked : () => onChanged(style.copyWith(fontId: font.id)),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    width: 76,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(AppRadii.control),
                      border: Border.all(color: selected ? c.accent : c.border, width: selected ? 2 : 1),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('بيت', style: TextStyle(fontFamily: font.family, fontSize: 24, height: 1.3, color: c.textPrimary)),
                              Text(font.id, style: context.textStyles.labelSmall?.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                        if (locked) const PositionedDirectional(top: 4, end: 4, child: ProBadge(compact: true)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabeledSlider(
          label: 'الحجم',
          value: style.fontSize,
          min: CardStyle.minFontSize,
          max: CardStyle.maxFontSize,
          divisions: (CardStyle.maxFontSize - CardStyle.minFontSize).round(),
          valueLabel: '${style.fontSize.round()}',
          onChanged: (v) => onChanged(style.copyWith(fontSize: v)),
        ),
        SwitchRow(label: 'خط عريض', value: style.bold, onChanged: (v) => onChanged(style.copyWith(bold: v))),
      ],
    );
  }
}
