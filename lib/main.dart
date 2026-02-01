import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config/routes/app_router.dart';
import 'config/theme/app_theme.dart';
import 'package:flutter/widgets.dart';
import 'shared/providers/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Define Arabic Locale constant
const Locale arabicLocale = Locale('ar', '');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox('poem_cards');
  await Hive.openBox('collections');

  runApp(const ProviderScope(child: DiwenekApp()));
}

class DiwenekApp extends ConsumerWidget {
  const DiwenekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    ThemeMode _getThemeMode(AppThemeMode mode) {
      switch (mode) {
        case AppThemeMode.light:
          return ThemeMode.light;
        case AppThemeMode.dark:
          return ThemeMode.dark;
        case AppThemeMode.system:
          return ThemeMode.system;
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl, // Enforce RTL globally
      child: MaterialApp.router(
        title: 'ديوانك', // App title in Arabic
        debugShowCheckedModeBanner: false,

        // Localization: RTL & Arabic Only
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          arabicLocale, // Arabic
        ],
        locale: arabicLocale, // Force Arabic

        // Theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _getThemeMode(themeMode), // Use theme from provider

        // Navigation
        routerConfig: ref.watch(routerProvider),
      ),
    );
  }
}
