import 'package:flutter/material.dart';

import '../../../config/theme/app_tokens.dart';
import '../../../config/theme/theme_context.dart';
import 'directional_icons.dart';
import 'icon_well.dart';

/// Inset grouped list (iOS Settings style): an optional caption above a
/// rounded surface whose rows are separated by inset hairlines.
class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, this.title, required this.children, this.footer});

  final String? title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(Divider(indent: AppSpacing.lg, endIndent: 0, color: c.separator));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, 0, AppSpacing.lg, 6),
            child: Text(title!, style: context.textStyles.labelMedium?.copyWith(color: c.textSecondary)),
          ),
        Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadii.group),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, 6, AppSpacing.lg, 0),
            child: Text(footer!, style: context.textStyles.bodySmall),
          ),
      ],
    );
  }
}

/// One row of a [GroupedSection].
class GroupedRow extends StatelessWidget {
  const GroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.value,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.accent = false,
    this.showChevron,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Current value shown at the end of the row ("تلقائي").
  final String? value;
  final Widget? trailing;
  final Widget? badge;
  final VoidCallback? onTap;
  final bool destructive;

  /// Tints the title as an action ("+ مجموعة جديدة").
  final bool accent;

  /// Defaults to true when the row is tappable and not destructive.
  final bool? showChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.textStyles;
    final chevron = showChevron ?? (onTap != null && !destructive);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: subtitle == null ? 48 : 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 10),
          child: Row(
            children: [
              if (icon != null) ...[
                IconWell(icon!, size: subtitle == null ? 32 : 40),
                const SizedBox(width: AppSpacing.md + 2),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: (subtitle == null ? text.bodyLarge : text.titleSmall)
                                ?.copyWith(
                              color: destructive ? c.destructive : (accent ? c.accent : null),
                              fontWeight: subtitle == null && !accent ? null : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badge != null) ...[const SizedBox(width: AppSpacing.sm), badge!],
                      ],
                    ),
                    if (subtitle != null) Text(subtitle!, style: text.bodySmall),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(value!, style: text.bodyLarge?.copyWith(color: c.textSecondary)),
              ],
              if (trailing != null) ...[const SizedBox(width: AppSpacing.sm), trailing!],
              if (chevron) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(DirectionalIcons.forward, color: c.tertiary, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
