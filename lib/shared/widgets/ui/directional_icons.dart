import 'package:flutter/material.dart';

/// Chevrons that follow reading direction (in Arabic, "back" points right).
abstract final class DirectionalIcons {
  static bool _rtl(BuildContext context) => Directionality.of(context) == TextDirection.rtl;

  static IconData back(BuildContext context) =>
      _rtl(context) ? Icons.chevron_right_rounded : Icons.chevron_left_rounded;

  static IconData forward(BuildContext context) =>
      _rtl(context) ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;
}
