import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../add_source.dart';
import 'quota_meter.dart';

/// Opens the "add a poem" sheet over the current screen.
Future<void> showAddPoemSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddPoemSheet(),
    );

/// Lists every source in one grouped list, with today's free quota below.
class AddPoemSheet extends ConsumerWidget {
  const AddPoemSheet({super.key});

  void _choose(BuildContext context, AddSource source) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    source.open(router);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(isProProvider).value ?? false;
    final text = context.textStyles;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: Text('أضف قصيدة', style: text.headlineSmall)),
                      Text('أين وجدت الأبيات؟', style: text.bodyMedium?.copyWith(color: context.colors.textSecondary)),
                    ],
                  ),
                ),
              ),
              CircleIconButton(
                icon: Icons.close_rounded,
                label: 'إغلاق',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GroupedSection(
            children: [
              for (final source in AddSource.values)
                GroupedRow(
                  icon: source.icon,
                  title: source.title,
                  subtitle: source.subtitle,
                  badge: source.isPro && !isPro ? const ProBadge() : null,
                  onTap: () => _choose(context, source),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const QuotaMeter(),
          if (isAndroid) ...[
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                'نصيحة: من تيك توك اضغط «مشاركة» ثم اختر ديوانك، فيصل المقطع مباشرةً.',
                style: text.bodySmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
