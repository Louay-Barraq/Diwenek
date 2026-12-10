import 'package:flutter/material.dart';

/// Chevrons for navigation. Material's chevrons set `matchTextDirection`, so
/// Flutter mirrors them in RTL: "forward" points left in Arabic on its own.
abstract final class DirectionalIcons {
  static const back = Icons.chevron_left_rounded;
  static const forward = Icons.chevron_right_rounded;
}
