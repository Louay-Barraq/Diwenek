import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/constants/legal.dart';
import '../../../../core/utils/arabic_plural.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../account_actions.dart';
import '../widgets/appearance_sheet.dart';

final _versionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// Account tab: who you are, Pro, preferences, about, and account actions.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    try {
      final ok = await ref.read(purchasesServiceProvider).restore();
      if (context.mounted) showAppSnack(context, ok ? 'تمت استعادة اشتراكك ✦' : 'لم نجد اشتراكاً سابقاً.');
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _manageSubscription(WidgetRef ref) async {
    final url = await ref.read(purchasesServiceProvider).managementUrl();
    await Legal.open(Uri.parse(url ?? 'https://play.google.com/store/account/subscriptions'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final isPro = ref.watch(isProProvider).value ?? false;
    final cards = ref.watch(userCardsProvider).value?.length ?? 0;
    final collections = ref.watch(userCollectionsProvider).value?.length ?? 0;
    final mode = ref.watch(themeModeProvider);
    final version = ref.watch(_versionProvider).value;
    final isGuest = user?.isAnonymous ?? true;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.xxxl),
          children: [
            const LargeTitleHeader(title: 'حسابي'),
            const SizedBox(height: AppSpacing.lg),
            _ProfileCard(user: user, isPro: isPro, cards: cards, collections: collections),
            if (isGuest) ...[
              const SizedBox(height: AppSpacing.section),
              GroupedSection(
                footer: 'أنت تستخدم التطبيق كضيف. اربط حساباً حتى لا تفقد قصائدك إن غيّرت هاتفك.',
                children: [
                  GroupedRow(
                    icon: Icons.cloud_upload_outlined,
                    title: 'احفظ ديوانك في حساب',
                    onTap: () => context.push(Routes.auth),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.section),
            if (!isPro) ...[
              _ProBanner(onTap: () => context.push(Routes.paywall)),
              const SizedBox(height: AppSpacing.md),
            ],
            GroupedSection(
              title: 'ديوانك برو',
              children: [
                if (isPro)
                  GroupedRow(
                    icon: Icons.workspace_premium_outlined,
                    title: 'إدارة الاشتراك',
                    value: 'فعّال',
                    onTap: () => _manageSubscription(ref),
                  ),
                GroupedRow(icon: Icons.restore_rounded, title: 'استعادة المشتريات', onTap: () => _restore(context, ref)),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            GroupedSection(
              title: 'التفضيلات',
              children: [
                GroupedRow(
                  icon: mode.icon,
                  title: 'المظهر',
                  value: mode.label,
                  onTap: () => showAppearanceSheet(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            GroupedSection(
              title: 'عن التطبيق',
              children: [
                GroupedRow(
                  icon: Icons.ios_share_rounded,
                  title: 'شارك ديوانك مع صديق',
                  onTap: () => SharePlus.instance.share(ShareParams(
                    text: 'جرّب تطبيق ديوانك: احفظ أبيات الشعر من الصور والفيديو وصمّمها بطاقات جميلة\n${Legal.playStore}',
                  )),
                ),
                GroupedRow(icon: Icons.mail_outline_rounded, title: 'تواصل معنا', onTap: () => Legal.open(Legal.support)),
                GroupedRow(
                  icon: Icons.privacy_tip_outlined,
                  title: 'سياسة الخصوصية',
                  onTap: () => Legal.open(Legal.privacy),
                ),
                GroupedRow(
                  icon: Icons.description_outlined,
                  title: 'شروط الاستخدام',
                  onTap: () => Legal.open(Legal.terms),
                ),
                GroupedRow(
                  icon: Icons.info_outline_rounded,
                  title: 'التراخيص',
                  onTap: () => showLicensePage(context: context, applicationName: 'ديوانك', applicationVersion: version),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
            GroupedSection(
              title: 'الحساب',
              footer: 'حذف الحساب لا يلغي اشتراك برو، ألغِه من Google Play.',
              children: [
                if (!isGuest) GroupedRow(title: 'تسجيل الخروج', onTap: () => confirmSignOut(context, ref)),
                GroupedRow(
                  title: 'حذف الحساب وكل البيانات',
                  destructive: true,
                  onTap: () => confirmDeleteAccount(context, ref, user),
                ),
              ],
            ),
            if (version != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              Text('ديوانك $version', textAlign: TextAlign.center, style: context.textStyles.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Avatar, name, email and library counts.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.isPro, required this.cards, required this.collections});

  final AppUser? user;
  final bool isPro;
  final int cards;
  final int collections;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final guest = user?.isAnonymous ?? true;
    final displayName = user?.displayName?.trim();
    final name = guest ? 'ضيف' : (displayName?.isNotEmpty ?? false) ? displayName! : 'شاعرنا';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(AppRadii.group)),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: BrandColors.ink,
            foregroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
            child: Text(
              name.characters.first,
              style: const TextStyle(fontFamily: AppFonts.display, color: BrandColors.paper, fontSize: 26, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(name, overflow: TextOverflow.ellipsis, style: context.textStyles.titleLarge)),
                    if (isPro) ...[const SizedBox(width: AppSpacing.sm), const ProBadge()],
                  ],
                ),
                if (!guest && user?.email != null)
                  Text(user!.email!, textDirection: TextDirection.ltr, style: context.textStyles.bodySmall),
                const SizedBox(height: 2),
                Text('${cardCountLabel(cards)} · ${collectionCountLabel(collections)}', style: context.textStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Invitation to Pro for free users.
class _ProBanner extends StatelessWidget {
  const _ProBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandColors.night,
      borderRadius: BorderRadius.circular(AppRadii.group),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              const Text('✦', style: TextStyle(color: BrandColors.gold, fontSize: 28)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ديوانك برو',
                      style: TextStyle(fontFamily: AppFonts.display, fontSize: 21, fontWeight: FontWeight.w700, color: BrandColors.paper),
                    ),
                    Text(
                      'الفيديو، استخراج بلا حدود، كل الخطوط، بلا علامة مائية',
                      style: TextStyle(fontSize: 13, color: BrandColors.paper.withValues(alpha: 0.75)),
                    ),
                  ],
                ),
              ),
              Icon(DirectionalIcons.forward(context), color: BrandColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}
