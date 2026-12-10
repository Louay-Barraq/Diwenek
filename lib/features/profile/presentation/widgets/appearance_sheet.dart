import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../shared/widgets/ui/ui.dart';

extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
        ThemeMode.system => 'تلقائي',
        ThemeMode.light => 'فاتح',
        ThemeMode.dark => 'داكن',
      };

  IconData get icon => switch (this) {
        ThemeMode.system => Icons.brightness_auto_outlined,
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
      };
}

Future<void> showAppearanceSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const _AppearanceSheet(),
    );

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('المظهر', style: context.textStyles.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            GroupedSection(
              footer: '«تلقائي» يتبع إعداد الجهاز.',
              children: [
                for (final m in ThemeMode.values)
                  Semantics(
                    selected: m == mode,
                    child: GroupedRow(
                      icon: m.icon,
                      title: m.label,
                      showChevron: false,
                      trailing: m == mode ? Icon(Icons.check_rounded, color: c.accent) : null,
                      onTap: () {
                        ref.read(themeModeProvider.notifier).set(m);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
