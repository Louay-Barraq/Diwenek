import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/collection_entity.dart';
import '../providers/library_providers.dart';

/// Create or edit a collection (name + colour). Returns the saved collection.
Future<CollectionEntity?> showCollectionEditor(
  BuildContext context,
  WidgetRef ref, {
  CollectionEntity? existing,
}) async {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return null;
  final controller = TextEditingController(text: existing?.name ?? '');
  var color = existing?.colorValue ?? CollectionColors.presets.first.toARGB32();

  final result = await showDialog<CollectionEntity>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(existing == null ? 'مجموعة جديدة' : 'تعديل المجموعة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'اسم المجموعة', hintText: 'مثال: الحكمة'),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in CollectionColors.presets)
                  GestureDetector(
                    onTap: () => setState(() => color = p.toARGB32()),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: p,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color == p.toARGB32() ? c.colors.textPrimary : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: color == p.toARGB32() ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(
                c,
                existing?.copyWith(name: name, colorValue: color) ??
                    CollectionEntity(
                      id: const Uuid().v4(),
                      uid: uid,
                      name: name,
                      cardIds: const [],
                      createdAt: DateTime.now(),
                      colorValue: color,
                    ),
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  if (result == null) return null;
  try {
    await ref.read(libraryRepositoryProvider).saveCollection(result);
    return result;
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
    return null;
  }
}

/// Bottom sheet to toggle a card's membership in collections.
Future<void> showAddToCollectionSheet(BuildContext context, WidgetRef ref, String cardId) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => _AddToCollectionSheet(cardId: cardId),
  );
}

class _AddToCollectionSheet extends ConsumerWidget {
  const _AddToCollectionSheet({required this.cardId});
  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(userCollectionsProvider).value ?? const [];
    final uid = ref.watch(currentUidProvider);
    final repo = ref.read(libraryRepositoryProvider);
    final c = context.colors;

    Future<void> toggle(String collectionId, bool add) async {
      if (uid == null) return;
      try {
        if (add) {
          await repo.addCardToCollection(uid, collectionId, cardId);
        } else {
          await repo.removeCardFromCollection(uid, collectionId, cardId);
        }
      } catch (e) {
        if (context.mounted) showErrorSnack(context, e);
      }
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xxl),
        children: [
          Row(
            children: [
              Expanded(child: Text('المجموعات', style: context.textStyles.headlineSmall)),
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('تم')),
            ],
          ),
          Text('اختر المجموعات التي تضم هذه البطاقة.', style: context.textStyles.bodyMedium?.copyWith(color: c.textSecondary)),
          const SizedBox(height: AppSpacing.lg),
          GroupedSection(
            children: [
              for (final col in collections)
                GroupedRow(
                  title: col.name,
                  trailing: Icon(
                    col.cardIds.contains(cardId) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: col.cardIds.contains(cardId) ? c.accent : c.tertiary,
                  ),
                  icon: Icons.folder_outlined,
                  showChevron: false,
                  onTap: () => toggle(col.id, !col.cardIds.contains(cardId)),
                ),
              GroupedRow(
                title: '+ مجموعة جديدة',
                accent: true,
                showChevron: false,
                onTap: () async {
                  final created = await showCollectionEditor(context, ref);
                  if (created != null) await toggle(created.id, true);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
