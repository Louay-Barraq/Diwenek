import 'package:flutter/material.dart';

import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';

/// Rounded square holding a row's icon.
class IconWell extends StatelessWidget {
  const IconWell(this.icon, {super.key, this.size = 40, this.background, this.foreground});

  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.accentSoft,
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Icon(icon, size: size * 0.55, color: foreground ?? c.onAccentSoft),
    );
  }
}
