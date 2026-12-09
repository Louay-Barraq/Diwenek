import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Semantic colours for the redesign, resolved per brightness.
///
/// Widgets read these through `context.colors` instead of hard-coding brand
/// hexes, so light and dark mode stay consistent.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.fill,
    required this.track,
    required this.separator,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.tertiary,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.goldText,
    required this.goldSoft,
    required this.hero,
    required this.onHero,
    required this.onHeroMuted,
    required this.success,
    required this.warning,
    required this.destructive,
  });

  /// Screen background (paper / night).
  final Color background;

  /// Grouped lists, cards and tiles on [background].
  final Color surface;

  /// Search fields, close buttons and other quiet fills.
  final Color fill;

  /// Segmented-control track.
  final Color track;

  /// Hairlines between rows in a group.
  final Color separator;

  /// Borders of bars and outlined controls.
  final Color border;

  final Color textPrimary;
  final Color textSecondary;

  /// Chevrons and placeholder glyphs.
  final Color tertiary;

  /// Primary action colour (ink / lapis).
  final Color accent;
  final Color onAccent;

  /// Icon wells and selected backgrounds.
  final Color accentSoft;
  final Color onAccentSoft;

  /// Gold that passes contrast as text or icon on [background].
  final Color goldText;

  /// Background of Pro chips and collection pills.
  final Color goldSoft;

  /// Brand hero surfaces (verse of the day, Pro banner).
  final Color hero;
  final Color onHero;
  final Color onHeroMuted;

  final Color success;
  final Color warning;
  final Color destructive;

  static const light = AppColors(
    background: BrandColors.paper,
    surface: Color(0xFFFFFFFF),
    fill: Color(0xFFE9E2D3),
    track: Color(0xFFE2DACA),
    separator: Color(0xFFEEE8DC),
    border: Color(0xFFE4DCCB),
    textPrimary: BrandColors.text,
    textSecondary: BrandColors.muted,
    tertiary: Color(0xFFB4ADBF),
    accent: BrandColors.ink,
    onAccent: BrandColors.paper,
    accentSoft: Color(0xFFEEF0F8),
    onAccentSoft: BrandColors.ink,
    goldText: BrandColors.goldText,
    goldSoft: Color(0xFFF6EBD2),
    hero: BrandColors.ink,
    onHero: BrandColors.paper,
    onHeroMuted: Color(0xFFC9CCE0),
    success: BrandColors.success,
    warning: BrandColors.warning,
    destructive: BrandColors.error,
  );

  static const dark = AppColors(
    background: BrandColors.night,
    surface: BrandColors.nightSurface,
    fill: Color(0xFF1E2548),
    track: Color(0xFF1E2548),
    separator: Color(0xFF232A4D),
    border: Color(0xFF232A4D),
    textPrimary: BrandColors.nightText,
    textSecondary: BrandColors.nightMuted,
    tertiary: Color(0xFF5A6190),
    accent: BrandColors.lapis,
    onAccent: BrandColors.night,
    accentSoft: Color(0xFF1E2548),
    onAccentSoft: Color(0xFFB8C6FF),
    goldText: BrandColors.gold,
    goldSoft: Color(0xFF3A3220),
    hero: BrandColors.nightSurface,
    onHero: BrandColors.paper,
    onHeroMuted: Color(0xFFA3A9C7),
    success: Color(0xFF6FCF9F),
    warning: Color(0xFFF0B45A),
    destructive: Color(0xFFFFB4AB),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      fill: l(fill, other.fill),
      track: l(track, other.track),
      separator: l(separator, other.separator),
      border: l(border, other.border),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      tertiary: l(tertiary, other.tertiary),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccentSoft: l(onAccentSoft, other.onAccentSoft),
      goldText: l(goldText, other.goldText),
      goldSoft: l(goldSoft, other.goldSoft),
      hero: l(hero, other.hero),
      onHero: l(onHero, other.onHero),
      onHeroMuted: l(onHeroMuted, other.onHeroMuted),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      destructive: l(destructive, other.destructive),
    );
  }
}
