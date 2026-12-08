import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/legal.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../../shared/widgets/common.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';

final _versionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authStateProvider).value;
    final isPro = ref.watch(isProProvider).value ?? false;
    final cardsCount = ref.watch(userCardsProvider).value?.length ?? 0;
    final collectionsCount = ref.watch(userCollectionsProvider).value?.length ?? 0;
    final mode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          _AccountHeader(user: user, isPro: isPro, cards: cardsCount, collections: collectionsCount),
          const SizedBox(height: 16),
          if (user?.isAnonymous ?? true)
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_upload_outlined, color: BrandColors.goldText),
                title: const Text('احفظ ديوانك في حساب'),
                subtitle: const Text('أنت تستخدم التطبيق كضيف. اربط حساباً حتى لا تفقد قصائدك.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.auth),
              ),
            ),
          _Section(title: 'ديوانك برو', children: [
            if (isPro)
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined, color: BrandColors.gold),
                title: const Text('اشتراكك فعّال'),
                subtitle: const Text('إدارة الاشتراك أو إلغاؤه من متجر Google Play'),
                onTap: () async {
                  final url = await ref.read(purchasesServiceProvider).managementUrl();
                  await Legal.open(Uri.parse(url ?? 'https://play.google.com/store/account/subscriptions'));
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.auto_awesome, color: BrandColors.gold),
                title: const Text('اشترك في برو'),
                subtitle: const Text('استخراج غير محدود، الفيديو، كل الخطوط، دون علامة مائية'),
                trailing: const ProBadge(compact: true),
                onTap: () => context.push(Routes.paywall),
              ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('استعادة المشتريات'),
              onTap: () async {
                try {
                  final ok = await ref.read(purchasesServiceProvider).restore();
                  if (context.mounted) {
                    showAppSnack(context, ok ? 'تمت استعادة اشتراكك ✨' : 'لم نجد اشتراكاً سابقاً.');
                  }
                } catch (e) {
                  if (context.mounted) showErrorSnack(context, e);
                }
              },
            ),
          ]),
          _Section(title: 'المظهر', children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('تلقائي'), icon: Icon(Icons.brightness_auto_outlined)),
                  ButtonSegment(value: ThemeMode.light, label: Text('فاتح'), icon: Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('داكن'), icon: Icon(Icons.dark_mode_outlined)),
                ],
                selected: {mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
              ),
            ),
          ]),
          _Section(title: 'عن التطبيق', children: [
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('شارك ديوانك مع صديق'),
              onTap: () => SharePlus.instance.share(ShareParams(
                text: 'جرّب تطبيق ديوانك: احفظ أبيات الشعر من الصور والفيديو وصمّمها بطاقات جميلة ✨\n${Legal.playStore}',
              )),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('تواصل معنا'),
              onTap: () => Legal.open(Legal.support),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('سياسة الخصوصية'),
              onTap: () => Legal.open(Legal.privacy),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('شروط الاستخدام'),
              onTap: () => Legal.open(Legal.terms),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('التراخيص'),
              subtitle: Text('الإصدار ${ref.watch(_versionProvider).value ?? ''}'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'ديوانك',
                applicationVersion: ref.read(_versionProvider).value,
              ),
            ),
          ]),
          _Section(title: 'الحساب', children: [
            if (!(user?.isAnonymous ?? true))
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('تسجيل الخروج'),
                onTap: () => _signOut(context, ref),
              ),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
              title: Text('حذف الحساب وكل البيانات', style: TextStyle(color: theme.colorScheme.error)),
              onTap: () => _deleteAccount(context, ref, user),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تسجيل الخروج؟'),
        content: const Text('ستبقى قصائدك محفوظة في حسابك، ويمكنك استعادتها بتسجيل الدخول مجدداً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('خروج')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref, AppUser? user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف الحساب نهائياً؟'),
        content: const Text(
          'سيتم حذف كل بطاقاتك ومجموعاتك وحسابك بشكل نهائي ولا يمكن التراجع.\n'
          'ملاحظة: حذف الحساب لا يلغي اشتراك برو، ألغِه من Google Play.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('احذف'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final repo = ref.read(authRepositoryProvider);
    final nav = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const BusyOverlay(message: 'جارٍ حذف بياناتك...'),
    );
    try {
      try {
        await repo.deleteAccount();
      } on ReauthRequiredException {
        nav.pop();
        if (!context.mounted) return;
        final reauthed = await _reauthenticate(context, repo, user);
        if (!reauthed || !context.mounted) return;
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const BusyOverlay(message: 'جارٍ حذف بياناتك...'),
        );
        await repo.deleteAccount();
      }
      nav.pop();
      if (context.mounted) showAppSnack(context, 'تم حذف حسابك وبياناتك.');
    } catch (e) {
      if (nav.canPop()) nav.pop();
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  Future<bool> _reauthenticate(BuildContext context, AuthRepository repo, AppUser? user) async {
    try {
      if (user?.usesGoogle ?? false) {
        return await repo.reauthenticate();
      }
      final controller = TextEditingController();
      final password = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('تأكيد الهوية'),
          content: TextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'كلمة المرور'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: const Text('تأكيد')),
          ],
        ),
      );
      controller.dispose();
      if (password == null || password.isEmpty) return false;
      return await repo.reauthenticate(password: password);
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
      return false;
    }
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.user, required this.isPro, required this.cards, required this.collections});
  final AppUser? user;
  final bool isPro;
  final int cards;
  final int collections;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final anon = user?.isAnonymous ?? true;
    final name = anon ? 'ضيف' : (user?.displayName?.trim().isNotEmpty ?? false ? user!.displayName! : 'شاعرنا');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: BrandColors.ink, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: BrandColors.gold,
                foregroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                child: Text(name.characters.first,
                    style: const TextStyle(color: BrandColors.ink, fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(color: BrandColors.paper)),
                      ),
                      if (isPro) ...[const SizedBox(width: 8), const ProBadge(compact: true)],
                    ]),
                    if (!anon && user?.email != null)
                      Text(user!.email!,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _Stat(value: cards, label: 'بطاقة'),
              Container(width: 1, height: 32, color: BrandColors.paper.withValues(alpha: 0.2)),
              _Stat(value: collections, label: 'مجموعة'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: const TextStyle(color: BrandColors.gold, fontSize: 22, fontWeight: FontWeight.w700)),
          Text(label, style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.75))),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 6),
            child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Card(child: Column(children: children)),
        ],
      ),
    );
  }
}
