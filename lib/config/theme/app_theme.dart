import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import 'app_colors_extension.dart';
import 'app_tokens.dart';

/// Material theme built from the brand tokens. Screens style themselves
/// through [AppColors] and the text theme, never with raw hex values.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light, AppColors.light);
  static ThemeData get dark => _build(Brightness.dark, AppColors.dark);

  /// Type scale: Amiri for titles and verse, Cairo for everything else.
  /// Large titles use the accent colour in light mode (ink on paper).
  static TextTheme _textTheme(Brightness brightness, AppColors c) {
    final title = brightness == Brightness.light ? BrandColors.ink : c.textPrimary;
    TextStyle amiri(double size, {double height = 1.3, Color? color}) => TextStyle(
        fontFamily: AppFonts.display, fontSize: size, fontWeight: FontWeight.w700, height: height, color: color ?? title);
    TextStyle cairo(double size, {FontWeight weight = FontWeight.w400, double height = 1.45, Color? color}) =>
        TextStyle(fontFamily: AppFonts.ui, fontSize: size, fontWeight: weight, height: height, color: color ?? c.textPrimary);
    return TextTheme(
      displaySmall: amiri(34),
      headlineMedium: amiri(30, height: 1.25),
      headlineSmall: amiri(26, height: 1.25),
      titleLarge: amiri(21, color: c.textPrimary),
      titleMedium: cairo(17, weight: FontWeight.w700, height: 1.35),
      titleSmall: cairo(16, weight: FontWeight.w600, height: 1.35),
      bodyLarge: cairo(16),
      bodyMedium: cairo(15),
      bodySmall: cairo(13, color: c.textSecondary),
      labelLarge: cairo(16, weight: FontWeight.w700),
      labelMedium: cairo(13, weight: FontWeight.w600),
      labelSmall: cairo(11, weight: FontWeight.w600),
    );
  }

  static ThemeData _build(Brightness brightness, AppColors c) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.onAccentSoft,
      secondary: BrandColors.gold,
      onSecondary: BrandColors.ink,
      tertiary: c.goldText,
      onTertiary: BrandColors.ink,
      error: c.destructive,
      onError: light ? Colors.white : BrandColors.night,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.background,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.fill,
      surfaceContainerHighest: c.fill,
      outline: c.border,
      outlineVariant: c.separator,
    );

    final textTheme = _textTheme(brightness, c);
    final control = BorderRadius.circular(AppRadii.control);
    final button = BorderRadius.circular(AppRadii.card);
    const buttonText = TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w700, fontSize: 17);

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: AppFonts.ui,
      colorScheme: scheme,
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: textTheme,
      dividerColor: c.separator,
      dividerTheme: DividerThemeData(color: c.separator, thickness: 1, space: 1),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.accent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(color: c.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.group)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          disabledBackgroundColor: c.fill,
          disabledForegroundColor: c.textSecondary,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: button),
          textStyle: buttonText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: button),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.accent,
          backgroundColor: c.surface,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(borderRadius: button),
          textStyle: buttonText.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          textStyle: const TextStyle(fontFamily: AppFonts.ui, fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: control, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: control, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: control, borderSide: BorderSide(color: c.accent, width: 1.5)),
        hintStyle: TextStyle(color: c.textSecondary, fontSize: 15),
        labelStyle: TextStyle(color: c.textSecondary),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: c.accent, selectionHandleColor: c.accent),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: light ? BrandColors.ink : c.fill,
        contentTextStyle: TextStyle(fontFamily: AppFonts.ui, fontSize: 15, fontWeight: FontWeight.w600, color: light ? BrandColors.paper : c.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.card)),
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: BrandColors.night.withValues(alpha: 0.42),
        showDragHandle: true,
        dragHandleColor: c.tertiary,
        dragHandleSize: const Size(40, 5),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.hero)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.textSecondary),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.control)),
        textStyle: textTheme.bodyLarge,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent, linearTrackColor: c.separator),
      sliderTheme: SliderThemeData(activeTrackColor: c.accent, inactiveTrackColor: c.track, thumbColor: c.accent),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onAccent : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : null),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.accentSoft,
        side: BorderSide.none,
        labelStyle: TextStyle(fontFamily: AppFonts.ui, color: c.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.control)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
