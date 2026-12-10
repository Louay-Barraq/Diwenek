import 'package:flutter/material.dart';

import '../../../config/theme/app_colors_extension.dart';
import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';
import '../../../core/errors/app_exception.dart';

void showAppSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      // Errors keep the themed pill (readable in both modes) and add an icon
      // in the light error tone, which contrasts with ink and with night.
      content: error
          ? Row(
              children: [
                Icon(Icons.error_outline_rounded, color: AppColors.dark.destructive, size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(message)),
              ],
            )
          : Text(message),
    ));
}

void showErrorSnack(BuildContext context, Object error) => showAppSnack(context, friendlyError(error), error: true);

/// Centered message for empty lists, with an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: c.accentSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: c.onAccentSoft),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(title, style: context.textStyles.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(message, style: context.textStyles.bodyMedium?.copyWith(color: c.textSecondary), textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: AppSpacing.xxl), action!],
          ],
        ),
      ),
    );
  }
}

/// Inline error with an optional retry action.
class ErrorPanel extends StatelessWidget {
  const ErrorPanel({super.key, required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.destructive.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: c.destructive),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: context.textStyles.bodyMedium)),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Full-screen blocking progress, for short destructive operations.
class BusyOverlay extends StatelessWidget {
  const BusyOverlay({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background.withValues(alpha: 0.92),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(dimension: 40, child: CircularProgressIndicator(strokeWidth: 3)),
            const SizedBox(height: AppSpacing.xl),
            Text(message, textAlign: TextAlign.center, style: context.textStyles.titleSmall),
          ],
        ),
      ),
    );
  }
}
