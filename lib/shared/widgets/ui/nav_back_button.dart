import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/theme/theme_context.dart';
import 'directional_icons.dart';

/// iOS-style back control: chevron plus the previous screen's name.
/// Use as `AppBar(leading: NavBackButton(label: ...), leadingWidth: NavBackButton.width)`.
class NavBackButton extends StatelessWidget {
  const NavBackButton({super.key, this.label = 'رجوع', this.onPressed});

  static const width = 120.0;

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.accent;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: onPressed ?? () => context.pop(),
        style: TextButton.styleFrom(padding: const EdgeInsetsDirectional.only(start: 4, end: 8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(DirectionalIcons.back(context), color: color, size: 28),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 16))),
          ],
        ),
      ),
    );
  }
}
