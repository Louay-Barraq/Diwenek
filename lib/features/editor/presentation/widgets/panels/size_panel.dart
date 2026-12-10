import 'package:flutter/material.dart';

import '../../../../../config/theme/app_tokens.dart';
import '../../../../../shared/widgets/ui/ui.dart';
import '../../../domain/card_style.dart';
import 'design_controls.dart';

/// Proportions, spacing and layout options.
class SizePanel extends StatelessWidget {
  const SizePanel({super.key, required this.style, required this.poet, required this.onChanged});

  final CardStyle style;

  /// The poet's name, or null when the poem has none (hides the toggle).
  final String? poet;
  final ValueChanged<CardStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedControl<CardRatio>(
          height: 44,
          segments: [for (final r in CardRatio.values) (r, '${r.label} ${r.caption}')],
          selected: style.ratio,
          onChanged: (r) => onChanged(style.copyWith(ratio: r)),
        ),
        const SizedBox(height: AppSpacing.sm),
        LabeledSlider(
          label: 'تباعد الأسطر',
          value: style.lineSpacing,
          min: CardStyle.minSpacing,
          max: CardStyle.maxSpacing,
          divisions: 22,
          valueLabel: style.lineSpacing.toStringAsFixed(1),
          onChanged: (v) => onChanged(style.copyWith(lineSpacing: v)),
        ),
        SwitchRow(
          label: 'تنسيق الصدر والعجز',
          subtitle: 'محاذاة الشطرين كما في الدواوين',
          value: style.smartLayout,
          onChanged: (v) => onChanged(style.copyWith(smartLayout: v)),
        ),
        if (poet != null)
          SwitchRow(
            label: 'إظهار اسم الشاعر',
            subtitle: poet,
            value: style.showPoet,
            onChanged: (v) => onChanged(style.copyWith(showPoet: v)),
          ),
      ],
    );
  }
}
