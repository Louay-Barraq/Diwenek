import 'package:flutter/material.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../providers/extraction_controller.dart';

/// Full-screen progress for an extraction: the source, each real step with
/// its status, and a way out. Replaces the old spinner overlay.
class ExtractionProgressView extends StatelessWidget {
  const ExtractionProgressView({super.key, required this.progress, required this.onCancel});

  final ExtractionProgress progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.textStyles;
    // System back cancels the extraction instead of leaving it running.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onCancel();
      },
      child: Material(
      color: c.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              const Spacer(),
              _SourcePreview(input: progress.input),
              const SizedBox(height: AppSpacing.xxl),
              Semantics(
                liveRegion: true,
                child: Text('نقرأ الأبيات...', style: text.headlineSmall, textAlign: TextAlign.center),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'يستغرق ذلك بضع ثوانٍ. ستراجع النتيجة قبل حفظها.',
                style: text.bodyMedium?.copyWith(color: c.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(AppRadii.group)),
                child: Column(
                  children: [
                    for (var i = 0; i < progress.steps.length; i++)
                      _StepRow(
                        label: progress.steps[i],
                        status: i < progress.current
                            ? _StepStatus.done
                            : i == progress.current
                                ? _StepStatus.active
                                : _StepStatus.pending,
                      ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              TextButton(onPressed: onCancel, child: const Text('إلغاء')),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

enum _StepStatus { done, active, pending }

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.status});
  final String label;
  final _StepStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget indicator = switch (status) {
      _StepStatus.done => Icon(Icons.check_circle_rounded, color: c.success, size: 22),
      _StepStatus.active => const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
      _StepStatus.pending => Icon(Icons.radio_button_unchecked_rounded, color: c.tertiary, size: 22),
    };
    return Semantics(
      label: '$label، ${switch (status) {
        _StepStatus.done => 'اكتمل',
        _StepStatus.active => 'جارٍ',
        _StepStatus.pending => 'في الانتظار',
      }}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox.square(dimension: 24, child: Center(child: indicator)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: context.textStyles.bodyLarge?.copyWith(
                  color: status == _StepStatus.pending ? c.textSecondary : c.textPrimary,
                  fontWeight: status == _StepStatus.active ? FontWeight.w700 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourcePreview extends StatelessWidget {
  const _SourcePreview({required this.input});
  final ExtractionInput input;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget? image = switch (input) {
      ImageInput(:final file) => Image.file(file, fit: BoxFit.cover),
      FramesInput(:final frames) when frames.isNotEmpty => Image.memory(frames.first, fit: BoxFit.cover),
      LinkInput(:final preview) when preview.thumbnail != null => Image.memory(preview.thumbnail!, fit: BoxFit.cover),
      _ => null,
    };
    return Container(
      width: 120,
      height: 150,
      decoration: BoxDecoration(color: c.accentSoft, borderRadius: BorderRadius.circular(AppRadii.card)),
      clipBehavior: Clip.antiAlias,
      child: image ??
          Icon(
            input is VideoInput ? Icons.videocam_outlined : Icons.link_rounded,
            size: 44,
            color: c.onAccentSoft,
          ),
    );
  }
}
