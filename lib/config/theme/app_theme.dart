import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: BrandColors.ink,
        onPrimary: BrandColors.paper,
        background: BrandColors.paper,
        surface: Colors.white,
        surfaceAlt: const Color(0xFFEFE8D8),
        text: BrandColors.text,
        muted: BrandColors.muted,
        outline: const Color(0xFFE3DAC6),
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: BrandColors.lapis,
        onPrimary: BrandColors.night,
        background: BrandColors.night,
        surface: BrandColors.nightSurface,
        surfaceAlt: const Color(0xFF1E2548),
        text: BrandColors.nightText,
        muted: BrandColors.nightMuted,
        outline: const Color(0xFF2A3260),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color text,
    required Color muted,
    required Color outline,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: brightness == Brightness.light ? const Color(0xFFDDE2F5) : const Color(0xFF26306A),
      onPrimaryContainer: brightness == Brightness.light ? BrandColors.ink : BrandColors.nightText,
      secondary: BrandColors.gold,
      onSecondary: BrandColors.ink,
      tertiary: brightness == Brightness.light ? BrandColors.goldText : BrandColors.gold,
      onTertiary: BrandColors.ink,
      error: brightness == Brightness.light ? BrandColors.error : const Color(0xFFFFB4AB),
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerLowest: background,
      surfaceContainerLow: background,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceAlt,
      surfaceContainerHighest: surfaceAlt,
      outline: outline,
      outlineVariant: outline,
    );

    final base = ThemeData(brightness: brightness, useMaterial3: true, fontFamily: AppFonts.ui);
    final textTheme = base.textTheme
        .copyWith(
          displaySmall: const TextStyle(fontFamily: AppFonts.display, fontSize: 34, fontWeight: FontWeight.w700),
          headlineMedium: const TextStyle(fontFamily: AppFonts.display, fontSize: 28, fontWeight: FontWeight.w700),
          headlineSmall: const TextStyle(fontFamily: AppFonts.display, fontSize: 24, fontWeight: FontWeight.w700),
          titleLarge: const TextStyle(fontFamily: AppFonts.display, fontSize: 22, fontWeight: FontWeight.w700),
          titleMedium: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          titleSmall: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          bodyLarge: const TextStyle(fontSize: 16, height: 1.5),
          bodyMedium: const TextStyle(fontSize: 14, height: 1.5),
          bodySmall: const TextStyle(fontSize: 12, height: 1.4),
          labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        )
        .apply(bodyColor: text, displayColor: text);

    final radius = BorderRadius.circular(14);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      dividerColor: outline,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: brightness == Brightness.light ? BrandColors.ink : text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: brightness == Brightness.light ? BrandColors.ink : text,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: outline)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: outline,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: outline, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brightness == Brightness.light ? BrandColors.ink : primary,
          textStyle: const TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: outline)),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: outline)),
        focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: primary, width: 2)),
        hintStyle: TextStyle(color: muted, fontSize: 14),
        labelStyle: TextStyle(color: muted),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: outline),
        labelStyle: TextStyle(fontFamily: AppFonts.ui, color: text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light ? BrandColors.ink : surfaceAlt,
        contentTextStyle: TextStyle(fontFamily: AppFonts.ui, color: brightness == Brightness.light ? BrandColors.paper : text),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(fontFamily: AppFonts.display, fontSize: 22, fontWeight: FontWeight.w700, color: text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontFamily: AppFonts.ui,
              fontSize: 12,
              fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: s.contains(WidgetState.selected) ? (brightness == Brightness.light ? BrandColors.ink : primary) : muted,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? (brightness == Brightness.light ? BrandColors.ink : primary) : muted,
            )),
      ),
      sliderTheme: base.sliderTheme.copyWith(activeTrackColor: primary, thumbColor: primary),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? onPrimary : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? primary : null),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
