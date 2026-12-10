import 'package:flutter/material.dart';

import '../../../config/theme/theme_context.dart';

/// Gold "✦ برو" marker for Pro-only features.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.compact = false});

  /// Shows only the star, for tight spots such as font chips.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7, vertical: 1),
      decoration: BoxDecoration(color: c.goldSoft, borderRadius: BorderRadius.circular(6)),
      child: Text(
        compact ? '✦' : '✦ برو',
        style: TextStyle(color: c.goldText, fontSize: 11, fontWeight: FontWeight.w700, height: 1.5),
      ),
    );
  }
}
