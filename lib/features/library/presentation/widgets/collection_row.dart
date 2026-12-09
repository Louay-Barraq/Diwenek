import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../domain/entities/collection_entity.dart';

/// A collection in the Library list: initial in its colour, name and count.
class CollectionRow extends StatelessWidget {
  const CollectionRow({super.key, required this.collection});
  final CollectionEntity collection;

  static String countLabel(int n) => switch (n) {
        0 => 'فارغة',
        1 => 'بطاقة واحدة',
        2 => 'بطاقتان',
        <= 10 => '$n بطاقات',
        _ => '$n بطاقة',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = CollectionColors.accent(collection.colorValue);
    final initial = collection.name.trim().isEmpty ? '؟' : collection.name.trim().characters.first;
    return InkWell(
      onTap: () => context.push(Routes.collection(collection.id)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadii.control)),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: CardColors.onBackground(color) == BrandColors.text ? BrandColors.ink : BrandColors.paper,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      collection.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleLarge?.copyWith(fontSize: 19, color: context.isDark ? c.textPrimary : BrandColors.ink),
                    ),
                    Text(countLabel(collection.cardIds.length), style: context.textStyles.bodySmall),
                  ],
                ),
              ),
              Icon(DirectionalIcons.forward(context), color: c.tertiary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
