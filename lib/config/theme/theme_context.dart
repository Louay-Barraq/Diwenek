import 'package:flutter/material.dart';

import 'app_colors_extension.dart';

/// Short accessors for the theme from widgets.
extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get textStyles => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
