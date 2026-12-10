import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../config/theme/app_tokens.dart';
import '../../../../../config/theme/theme_context.dart';
import '../../../../../core/constants/app_fonts.dart';
import '../../../../../shared/widgets/ui/ui.dart';
import '../../../domain/card_style.dart';
import 'design_controls.dart';

/// Typeface, size and weight.
class FontPanel extends StatefulWidget {
  const FontPanel({super.key, required this.style, required this.isPro, required this.onChanged, required this.onLocked});

  final CardStyle style;
  final bool isPro;
  final ValueChanged<CardStyle> onChanged;

  /// Called when a free user taps a Pro font.
  final VoidCallback onLocked;

  @override
  State<FontPanel> createState() => _FontPanelState();
}

class _FontPanelState extends State<FontPanel> {
  static const _tileWidth = 76.0;
  static const _gap = AppSpacing.sm;

  // Start with the card's font in view (it may be far down the list).
  late final _scroll = ScrollController(initialScrollOffset: _offsetFor(widget.style.fontId));

  /// Puts the selected tile second, so the one before it still shows.
  static double _offsetFor(String fontId) {
    final index = CardFont.all.indexWhere((f) => f.id == fontId);
    return math.max(0, index - 1) * (_tileWidth + _gap);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final isPro = widget.isPro;
    final onChanged = widget.onChanged;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 84,
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: CardFont.all.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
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
                  onTap: locked ? widget.onLocked : () => onChanged(style.copyWith(fontId: font.id)),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    width: _tileWidth,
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
