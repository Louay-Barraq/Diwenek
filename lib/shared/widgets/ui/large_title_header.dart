import 'package:flutter/material.dart';

import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';

/// Top of a tab screen: optional eyebrow, large Amiri title, optional
/// subtitle, and a trailing action aligned with the title.
class LargeTitleHeader extends StatelessWidget {
  const LargeTitleHeader({super.key, required this.title, this.eyebrow, this.subtitle, this.trailing});

  final String title;
  final String? eyebrow;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null)
                  Text(eyebrow!, style: text.labelMedium?.copyWith(color: context.colors.textSecondary, fontSize: 14)),
                Semantics(header: true, child: Text(title, style: text.displaySmall)),
                ?subtitle,
              ],
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: trailing),
        ],
      ),
    );
  }
}
