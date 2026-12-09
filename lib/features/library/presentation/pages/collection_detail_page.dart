import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/poem_card_entity.dart';
import '../providers/library_providers.dart';
import '../widgets/card_grid.dart';
import '../widgets/collection_dialogs.dart';

class CollectionDetailPage extends ConsumerWidget {
  const CollectionDetailPage({super.key, required this.collectionId});
  final String collectionId;

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref, PoemCardEntity card) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('إزالة من المجموعة؟'),
        content: const Text('ستبقى البطاقة في مكتبتك.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إزالة')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(libraryRepositoryProvider).removeCardFromCollection(uid, collectionId, card.id);
    } catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionByIdProvider(collectionId));
    final allCards = ref.watch(userCardsProvider).value ?? const <PoemCardEntity>[];

    if (collection == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(userCollectionsProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.folder_off_outlined,
                title: 'المجموعة غير موجودة',
                message: 'ربما حُذفت من جهاز آخر.',
              ),
      );
    }

    final byId = {for (final c in allCards) c.id: c};
    final cards = collection.cardIds.reversed.map((id) => byId[id]).whereType<PoemCardEntity>().toList();
    final color = CollectionColors.accent(collection.colorValue);

    return Scaffold(
      appBar: AppBar(
        leading: const NavBackButton(label: 'المكتبة'),
        leadingWidth: NavBackButton.width,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 6, backgroundColor: color),
            const SizedBox(width: 8),
            Flexible(child: Text(collection.name, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                await showCollectionEditor(context, ref, existing: collection);
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('حذف المجموعة؟'),
                    content: const Text('ستبقى البطاقات محفوظة في مكتبتك.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
                      FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
                    ],
                  ),
                );
                if (ok != true) return;
                final uid = ref.read(currentUidProvider);
                if (uid == null) return;
                try {
                  await ref.read(libraryRepositoryProvider).deleteCollection(uid, collection.id);
                  if (context.mounted) context.pop();
                } catch (e) {
                  if (context.mounted) showErrorSnack(context, e);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('تعديل')),
              PopupMenuItem(value: 'delete', child: Text('حذف المجموعة')),
            ],
          ),
        ],
      ),
      body: cards.isEmpty
          ? const EmptyState(
              icon: Icons.style_outlined,
              title: 'المجموعة فارغة',
              message: 'افتح أي بطاقة واختر «نقل» لإضافتها هنا.',
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xxxl),
                  sliver: CardGrid(cards: cards, onLongPress: (card) => _confirmRemove(context, ref, card)),
                ),
              ],
            ),
    );
  }
}
