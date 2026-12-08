import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../editor/presentation/widgets/poem_card_preview.dart';
import '../../../extraction/presentation/widgets/extraction_runner.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'ليلة شاعرية';
    if (h < 12) return 'صباح الشعر';
    if (h < 18) return 'طاب يومك';
    return 'مساء الشعر';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authStateProvider).value;
    final isPro = ref.watch(isProProvider).value ?? false;
    final cards = ref.watch(userCardsProvider).value ?? const [];
    final collections = ref.watch(userCollectionsProvider).value ?? const [];
    final name = user?.displayName?.split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            Row(
              children: [
                Image.asset(
                  theme.brightness == Brightness.light ? 'assets/images/logo_ink.png' : 'assets/images/logo_paper.png',
                  width: 40,
                  height: 40,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_greeting()}${name != null ? '، $name' : ''}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      Text('ديوانك', style: theme.textTheme.headlineMedium?.copyWith(height: 1.2)),
                    ],
                  ),
                ),
                if (!isPro)
                  ActionChip(
                    avatar: const Icon(Icons.auto_awesome, size: 16, color: BrandColors.gold),
                    label: const Text('برو'),
                    onPressed: () => context.push(Routes.paywall),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FadeInEntry(child: _HeroCard(isPro: isPro)),
            const SizedBox(height: 28),
            _SectionTitle(
              title: 'أحدث بطاقاتك',
              onSeeAll: cards.isEmpty ? null : () => context.go(Routes.cards),
            ),
            const SizedBox(height: 12),
            if (cards.isEmpty)
              _HintBox(
                icon: Icons.style_outlined,
                text: 'لم تصمّم أي بطاقة بعد. أضف قصيدتك الأولى من صورة أو فيديو أو رابط.',
              )
            else
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cards.length.clamp(0, 10),
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => context.push(Routes.card(cards[i].id)),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: SizedBox(height: 190, child: PoemCardPreview.fromCard(cards[i])),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 28),
            _SectionTitle(
              title: 'مجموعاتك',
              onSeeAll: () => context.go(Routes.collections),
            ),
            const SizedBox(height: 12),
            if (collections.isEmpty)
              _HintBox(
                icon: Icons.collections_bookmark_outlined,
                text: 'نظّم قصائدك في مجموعات مثل «الحكمة» أو «الغزل».',
              )
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.7,
                children: [
                  for (final c in collections.take(4))
                    _CollectionTile(
                      name: c.name,
                      count: c.cardIds.length,
                      color: CollectionColors.accent(c.colorValue),
                      onTap: () => context.push(Routes.collection(c.id)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.isPro});
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandColors.ink,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.push(Routes.add),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'رأيت بيتاً أعجبك؟',
                style: TextStyle(fontFamily: AppFonts.display, fontSize: 26, fontWeight: FontWeight.w700, color: BrandColors.paper),
              ),
              const SizedBox(height: 6),
              Text(
                'استخرجه من صورة أو فيديو أو رابط تيك توك، ونسّقه بطاقة تليق به.',
                style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.8), height: 1.5),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(color: BrandColors.gold, borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: BrandColors.ink, size: 18),
                        SizedBox(width: 6),
                        Text('أضف قصيدة', style: TextStyle(color: BrandColors.ink, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.7)),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: Theme.of(context).colorScheme.copyWith(onSurfaceVariant: BrandColors.paper.withValues(alpha: 0.7)),
                        ),
                        child: QuotaHint(isPro: isPro),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: const Text('عرض الكل')),
      ],
    );
  }
}

class _HintBox extends StatelessWidget {
  const _HintBox({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.tertiary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        ],
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.name, required this.count, required this.color, required this.onTap});
  final String name;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? Color.lerp(color, Colors.white, 0.55)! : color;
    return Material(
      color: color.withValues(alpha: dark ? 0.22 : 0.10),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: fg)),
              Text('$count بطاقة', style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
