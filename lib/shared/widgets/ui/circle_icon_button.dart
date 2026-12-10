import 'package:flutter/material.dart';

import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';

enum CircleIconButtonStyle {
  /// Solid accent: the screen's primary action (e.g. add).
  prominent,

  /// Quiet fill: close and secondary actions.
  quiet,

  /// Translucent paper, for use on hero surfaces.
  onHero,
}

/// 44 pt circular icon button with a required accessibility label.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.style = CircleIconButtonStyle.quiet,
    this.iconSize,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final CircleIconButtonStyle style;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (style) {
      CircleIconButtonStyle.prominent => (c.accent, c.onAccent),
      CircleIconButtonStyle.quiet => (c.fill, c.textSecondary),
      CircleIconButtonStyle.onHero => (c.onHero.withValues(alpha: 0.12), c.onHero),
    };
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: bg,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppSpacing.touchTarget,
              child: Icon(icon, color: fg, size: iconSize ?? (style == CircleIconButtonStyle.quiet ? 18 : 22)),
            ),
          ),
        ),
      ),
    );
  }
}
