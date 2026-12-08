import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_limits.dart';
import '../../../core/constants/legal.dart';
import '../../../shared/widgets/common.dart';
import 'pro_providers.dart';

final _offeringProvider = FutureProvider.autoDispose<Offering?>((ref) {
  return ref.watch(purchasesServiceProvider).currentOffering();
});

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.reason});

  /// Optional context shown at the top, e.g. "video extraction is Pro".
  final String? reason;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  Package? _selected;
  bool _busy = false;

  static const _benefits = <(IconData, String)>[
    (Icons.movie_outlined, 'استخراج الأبيات من مقاطع الفيديو بالاستماع إلى الإلقاء'),
    (Icons.all_inclusive_rounded, 'استخراج غير محدود من الصور واللقطات والروابط'),
    (Icons.font_download_outlined, 'جميع الخطوط العربية: شهرزاد، نسخ، رقعة، كوفي، لطيف'),
    (Icons.water_drop_outlined, 'بطاقات بلا علامة مائية'),
    (Icons.favorite_border_rounded, 'دعم تطوير ديوانك وإضافة ميزات جديدة'),
  ];

  Future<void> _purchase(Package p) async {
    setState(() => _busy = true);
    try {
      final ok = await ref.read(purchasesServiceProvider).purchase(p);
      if (ok && mounted) {
        showAppSnack(context, 'مرحباً بك في ديوانك برو ✦');
        context.pop(true);
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    try {
      final ok = await ref.read(purchasesServiceProvider).restore();
      if (!mounted) return;
      showAppSnack(context, ok ? 'تمت استعادة اشتراكك ✦' : 'لم نجد اشتراكاً سابقاً لهذا الحساب.');
      if (ok) context.pop(true);
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(purchasesServiceProvider);
    final isPro = ref.watch(isProProvider).value ?? false;
    final offering = ref.watch(_offeringProvider);

    return Scaffold(
      backgroundColor: BrandColors.ink,
      appBar: AppBar(
        backgroundColor: BrandColors.ink,
        foregroundColor: BrandColors.paper,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Center(child: Image.asset('assets/images/logo_paper.png', width: 96, height: 96)),
            const SizedBox(height: 8),
            const Text(
              'ديوانك برو',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Amiri', fontSize: 34, fontWeight: FontWeight.w700, color: BrandColors.paper),
            ),
            const SizedBox(height: 4),
            Text(
              widget.reason ?? 'كل بيت تحبّه، محفوظ بالجمال الذي يستحقه',
              textAlign: TextAlign.center,
              style: const TextStyle(color: BrandColors.gold, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            for (final (icon, text) in _benefits)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Icon(icon, color: BrandColors.gold),
                    const SizedBox(width: 14),
                    Expanded(child: Text(text, style: const TextStyle(color: BrandColors.paper, fontSize: 15))),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (isPro)
              const _Note(text: 'اشتراكك في ديوانك برو مفعّل. شكراً لدعمك ✦')
            else if (!service.isAvailable)
              const _Note(text: 'الاشتراكات غير متاحة حالياً. ستتوفر قريباً.')
            else
              offering.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator(color: BrandColors.gold)),
                ),
                error: (_, _) => const _Note(text: 'تعذّر تحميل الخطط. تحقّق من اتصالك وحاول مجدداً.'),
                data: (o) {
                  final packages = o?.availablePackages ?? const <Package>[];
                  if (packages.isEmpty) return const _Note(text: 'لا توجد خطط متاحة حالياً.');
                  final sorted = [...packages]..sort((a, b) => _rank(a).compareTo(_rank(b)));
                  final selected = _selected ?? sorted.first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in sorted)
                        _PlanTile(
                          package: p,
                          selected: p.identifier == selected.identifier,
                          badge: p.packageType == PackageType.annual ? 'الأوفر' : null,
                          onTap: () => setState(() => _selected = p),
                        ),
                      const SizedBox(height: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: BrandColors.gold, foregroundColor: BrandColors.ink),
                        onPressed: _busy ? null : () => _purchase(selected),
                        child: _busy
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(_ctaFor(selected)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'يتجدّد الاشتراك تلقائياً ما لم تُلغِه قبل 24 ساعة على الأقل من نهاية الفترة الحالية. '
                        'يمكنك الإدارة أو الإلغاء في أي وقت من Google Play.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.7), fontSize: 11.5),
                      ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 12),
            if (!isPro && service.isAvailable)
              TextButton(
                onPressed: _busy ? null : _restore,
                style: TextButton.styleFrom(foregroundColor: BrandColors.paper),
                child: const Text('استعادة المشتريات'),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: BrandColors.paper.withValues(alpha: 0.8)),
                  onPressed: () => Legal.open(Legal.terms),
                  child: const Text('شروط الاستخدام'),
                ),
                Text('·', style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.6))),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: BrandColors.paper.withValues(alpha: 0.8)),
                  onPressed: () => Legal.open(Legal.privacy),
                  child: const Text('سياسة الخصوصية'),
                ),
              ],
            ),
            Text(
              'الخطة المجانية: ${AppLimits.freeDailyExtractions} محاولات استخراج يومياً من الصور واللقطات والروابط.',
              textAlign: TextAlign.center,
              style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.6), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  static int _rank(Package p) => switch (p.packageType) {
        PackageType.annual => 0,
        PackageType.monthly => 1,
        PackageType.weekly => 2,
        PackageType.lifetime => 3,
        _ => 4,
      };

  static String _ctaFor(Package p) {
    final intro = p.storeProduct.introductoryPrice;
    if (intro != null && intro.price == 0) return 'ابدأ التجربة المجانية';
    return 'اشترك الآن';
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.package, required this.selected, required this.onTap, this.badge});
  final Package package;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  String get _title => switch (package.packageType) {
        PackageType.annual => 'سنوي',
        PackageType.monthly => 'شهري',
        PackageType.weekly => 'أسبوعي',
        PackageType.lifetime => 'مدى الحياة',
        _ => package.storeProduct.title,
      };

  String get _period => switch (package.packageType) {
        PackageType.annual => ' / سنة',
        PackageType.monthly => ' / شهر',
        PackageType.weekly => ' / أسبوع',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final product = package.storeProduct;
    final monthly = package.packageType == PackageType.annual && product.pricePerMonthString != null
        ? 'أي ${product.pricePerMonthString} شهرياً'
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? BrandColors.paper.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? BrandColors.gold : BrandColors.paper.withValues(alpha: 0.25), width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? BrandColors.gold : BrandColors.paper.withValues(alpha: 0.6)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(_title, style: const TextStyle(color: BrandColors.paper, fontWeight: FontWeight.w700, fontSize: 16)),
                      if (badge != null) ...[const SizedBox(width: 8), const ProBadge(compact: false)],
                    ]),
                    if (monthly != null)
                      Text(monthly, style: TextStyle(color: BrandColors.paper.withValues(alpha: 0.7), fontSize: 12)),
                  ],
                ),
              ),
              Text('${product.priceString}$_period',
                  style: const TextStyle(color: BrandColors.paper, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BrandColors.paper.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: BrandColors.paper)),
    );
  }
}
