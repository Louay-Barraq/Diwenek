import 'package:flutter/material.dart';

import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';

/// Sticky footer holding a screen's primary action, above the home indicator.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child, this.background});

  final Widget child;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: (background ?? c.background).withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 0),
          child: child,
        ),
      ),
    );
  }
}
