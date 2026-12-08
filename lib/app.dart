import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/routes/app_router.dart';
import 'config/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/paywall/presentation/pro_providers.dart';
import 'shared/providers/theme_provider.dart';

const arabicLocale = Locale('ar');

class DiwenekApp extends ConsumerWidget {
  const DiwenekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keep RevenueCat's customer in sync with the Firebase user.
    ref.listen<String?>(currentUidProvider, (_, uid) {
      if (uid != null) ref.read(purchasesServiceProvider).identify(uid);
    });

    return MaterialApp.router(
      title: 'ديوانك',
      debugShowCheckedModeBanner: false,
      locale: arabicLocale,
      supportedLocales: const [arabicLocale],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
