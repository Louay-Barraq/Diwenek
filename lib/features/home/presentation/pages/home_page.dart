import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../extraction/presentation/providers/extraction_controller.dart';
import '../../../extraction/presentation/widgets/add_poem_sheet.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../providers/home_providers.dart';
import '../widgets/daily_verse_card.dart';
import '../widgets/quick_add_grid.dart';
import '../widgets/recent_cards_strip.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(authStateProvider).value?.displayName?.split(' ').first;
    final cards = ref.watch(userCardsProvider).value ?? const [];
    final dailyVerse = ref.watch(dailyVerseProvider);
    final text = context.textStyles;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.xxxl),
          children: [
            LargeTitleHeader(
              eyebrow: '${greetingFor(DateTime.now())}${name != null ? '، $name' : ''}',
              title: 'ديوانك',
              subtitle: const _QuotaLine(),
              trailing: CircleIconButton(
                icon: Icons.add_rounded,
                label: 'أضف قصيدة',
                style: CircleIconButtonStyle.prominent,
                onPressed: () => showAddPoemSheet(context),
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            FadeInEntry(
              child: dailyVerse != null
                  ? DailyVerseCard(verse: dailyVerse)
                  : WelcomeCard(onAdd: () => showAddPoemSheet(context)),
            ),
            const SizedBox(height: AppSpacing.section),
            Text('أضف قصيدة من', style: text.titleMedium),
            const SizedBox(height: 10),
            const QuickAddGrid(),
            if (cards.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.section),
              Row(
                children: [
                  Expanded(child: Text('أحدث البطاقات', style: text.titleMedium)),
                  TextButton(onPressed: () => context.go(Routes.library), child: const Text('عرض الكل')),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              RecentCardsStrip(cards: cards.take(10).toList()),
            ],
          ],
        ),
      ),
    );
  }
}

/// "3 free extractions left today · ✦ Pro", or nothing for Pro users.
class _QuotaLine extends ConsumerWidget {
  const _QuotaLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(isProProvider).value ?? false;
    final remaining = ref.watch(remainingExtractionsProvider).value;
    if (isPro || remaining == null) return const SizedBox.shrink();
    final c = context.colors;
    final label = switch (remaining) {
      0 => 'انتهت استخراجات اليوم المجانية',
      1 => 'استخراج واحد متبقٍّ اليوم',
      2 => 'استخراجان متبقيان اليوم',
      _ => '$remaining استخراجات متبقية اليوم',
    };
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$label · ', style: TextStyle(fontSize: 13, color: c.textSecondary)),
        InkWell(
          onTap: () => context.push(Routes.paywall),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text('✦ برو', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.goldText)),
          ),
        ),
      ],
    );
  }
}
