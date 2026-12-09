import 'package:flutter/animation.dart';

/// Spacing scale (logical px). Screens use [screen] as their side margin.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;

  static const screen = lg;
  static const section = xl;

  /// Minimum touch target (Apple HIG and Material both ask for 44–48).
  static const touchTarget = 44.0;
}

/// Corner radii by component family.
abstract final class AppRadii {
  static const control = 12.0;
  static const card = 16.0;
  static const group = 18.0;
  static const hero = 24.0;
  static const sheet = 28.0;
}

/// Motion tokens from the brand book.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const medium = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 480);

  /// Delay between verses as they "settle" after an extraction.
  static const verseStagger = Duration(milliseconds: 60);

  static const standard = Curves.easeOutCubic;
  static const emphasized = Curves.easeInOutCubic;
}
