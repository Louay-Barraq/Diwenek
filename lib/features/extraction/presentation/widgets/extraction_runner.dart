import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../shared/widgets/common.dart';
import '../../domain/entities/poem_entity.dart';
import '../providers/extraction_controller.dart';

/// Runs an extraction and handles the outcome uniformly: open the editor on
/// success, the paywall when Pro/quota is needed, or explain empty results.
Future<void> runExtraction(
  BuildContext context,
  WidgetRef ref,
  ExtractionInput input, {
  String? emptyHint,
}) async {
  final controller = ref.read(extractionControllerProvider.notifier);
  final poem = await controller.extract(input);
  if (!context.mounted) return;

  if (poem == null) {
    final state = ref.read(extractionControllerProvider);
    if (state.needsPro) {
      controller.clearError();
      context.push(Routes.paywall, extra: state.error);
    } else if (state.error != null) {
      showAppSnack(context, state.error!, error: true);
      controller.clearError();
    }
    return;
  }

  if (poem.isEmpty) {
    final write = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('لم نجد أبياتاً'),
        content: Text(emptyHint ??
            'لم يتعرّف الذكاء الاصطناعي على أبيات شعرية هنا. جرّب محتوى أوضح، أو اكتب الأبيات بنفسك.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('حسناً')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('كتابة يدوية')),
        ],
      ),
    );
    if (write == true && context.mounted) {
      context.push(Routes.editor, extra: const PoemEntity(verses: []));
    }
    return;
  }

  context.push(Routes.editor, extra: poem);
}

/// Shows remaining free extractions, or nothing for Pro users.
class QuotaHint extends ConsumerWidget {
  const QuotaHint({super.key, required this.isPro});
  final bool isPro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isPro) return const SizedBox.shrink();
    final remaining = ref.watch(remainingExtractionsProvider).value;
    if (remaining == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Text(
      remaining > 0
          ? 'متبقٍّ لك اليوم: $remaining من المحاولات المجانية'
          : 'انتهت محاولاتك المجانية لليوم — تتجدّد غداً',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}
