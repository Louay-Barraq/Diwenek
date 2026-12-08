import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_limits.dart';
import '../../../../shared/widgets/common.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../../domain/entities/poem_entity.dart';
import '../widgets/extraction_runner.dart';

/// Hub: choose where to extract poetry from.
class AddContentPage extends ConsumerWidget {
  const AddContentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(isProProvider).value ?? false;
    final theme = Theme.of(context);
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة قصيدة')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('من أين تريد استخراج الشعر؟', style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            QuotaHint(isPro: isPro),
            const SizedBox(height: 20),
            _SourceTile(
              icon: Icons.image_outlined,
              title: 'صورة',
              subtitle: 'لقطة شاشة أو صورة لديوان أو منشور',
              onTap: () => context.push(Routes.image),
            ),
            _SourceTile(
              icon: Icons.movie_outlined,
              title: 'مقطع فيديو',
              subtitle: 'نستمع إلى الإلقاء ونقرأ الأبيات على الشاشة (حتى ${AppLimits.maxVideoDuration.inSeconds} ثانية)',
              trailing: isPro ? null : const ProBadge(),
              onTap: () => context.push(Routes.video),
            ),
            _SourceTile(
              icon: Icons.burst_mode_outlined,
              title: 'لقطات من فيديو',
              subtitle: 'اختر اللحظات التي تظهر فيها الأبيات مكتوبة',
              onTap: () => context.push(Routes.frames),
            ),
            _SourceTile(
              icon: Icons.link_rounded,
              title: 'رابط تيك توك أو يوتيوب',
              subtitle: 'نقرأ الأبيات من وصف المنشور وصورة غلافه',
              onTap: () => context.push(Routes.link),
            ),
            _SourceTile(
              icon: Icons.edit_note_rounded,
              title: 'كتابة يدوية',
              subtitle: 'اكتب الأبيات بنفسك',
              onTap: () => context.push(Routes.editor, extra: const PoemEntity(verses: [])),
            ),
            if (isAndroid) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.tips_and_updates_outlined, color: theme.colorScheme.onPrimaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'نصيحة: في تيك توك اضغط «مشاركة» ثم «حفظ الفيديو»، أو شارك المقطع مباشرةً إلى ديوانك.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: theme.dividerColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                      ]),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
