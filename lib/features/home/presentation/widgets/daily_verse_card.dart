import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../domain/daily_verse.dart';

/// Hero card: today's verse from the user's diwan.
class DailyVerseCard extends StatelessWidget {
  const DailyVerseCard({super.key, required this.verse});
  final DailyVerse verse;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final verseStyle = TextStyle(fontFamily: AppFonts.display, fontSize: 21, height: 1.7, color: c.onHero);
    final source = [verse.poet, if (verse.collectionName != null) 'مجموعة «${verse.collectionName}»'].nonNulls.join(' · ');

    return Material(
      color: c.hero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.hero),
        side: context.isDark ? BorderSide(color: c.border) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.card(verse.cardId)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'بيت اليوم من ديوانك',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BrandColors.gold),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(verse.verse.sadr, textAlign: TextAlign.center, style: verseStyle),
              if (verse.verse.ajuz.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                const Center(child: VerseCaesura(barWidth: 22)),
                const SizedBox(height: AppSpacing.sm),
                Text(verse.verse.ajuz, textAlign: TextAlign.center, style: verseStyle),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(source, style: TextStyle(fontSize: 13, color: c.onHeroMuted), overflow: TextOverflow.ellipsis),
                  ),
                  CircleIconButton(
                    icon: Icons.ios_share_rounded,
                    label: 'مشاركة البيت',
                    style: CircleIconButtonStyle.onHero,
                    iconSize: 20,
                    onPressed: () => SharePlus.instance.share(ShareParams(text: verse.shareText)),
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

/// Shown instead of [DailyVerseCard] until the library has a verse.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.hero,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: context.isDark ? Border.all(color: c.border) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'رأيت بيتاً أعجبك؟',
            style: TextStyle(fontFamily: AppFonts.display, fontSize: 26, fontWeight: FontWeight.w700, color: c.onHero),
          ),
          const SizedBox(height: 6),
          Text(
            'استخرجه من صورة أو فيديو أو رابط، ونسّقه بطاقة تليق به. سيظهر هنا كل يوم بيت من ديوانك.',
            style: TextStyle(color: c.onHeroMuted, height: 1.6),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: onAdd,
            style: FilledButton.styleFrom(
              backgroundColor: BrandColors.paper,
              foregroundColor: BrandColors.ink,
              minimumSize: const Size(0, 48),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('أضف قصيدتك الأولى'),
          ),
        ],
      ),
    );
  }
}
