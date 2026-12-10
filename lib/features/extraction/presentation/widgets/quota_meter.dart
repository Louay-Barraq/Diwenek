import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_limits.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../providers/extraction_controller.dart';

/// Today's free extractions as a progress bar, with the Pro upsell.
/// Renders nothing for Pro users.
class QuotaMeter extends ConsumerWidget {
  const QuotaMeter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(isProProvider).value ?? false;
    final remaining = ref.watch(remainingExtractionsProvider).value;
    if (isPro || remaining == null) return const SizedBox.shrink();

    const limit = AppLimits.freeDailyExtractions;
    final used = (limit - remaining).clamp(0, limit);
    final c = context.colors;
    final text = context.textStyles;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(AppRadii.group)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('استخراجات اليوم', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
              Text('$used من $limit', style: text.bodyMedium?.copyWith(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(value: used / limit, minHeight: 6, backgroundColor: c.separator),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push(Routes.paywall),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, AppSpacing.touchTarget),
                foregroundColor: c.goldText,
              ),
              child: Text(
                remaining > 0 ? 'استخراج غير محدود مع ديوانك برو ✦' : 'انتهت محاولات اليوم. جرّب ديوانك برو ✦',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
