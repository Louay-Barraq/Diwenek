import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../../shared/widgets/common.dart';
import '../../../editor/presentation/widgets/poem_card_preview.dart';
import '../../domain/entities/collection_entity.dart';
import '../providers/library_providers.dart';
import '../widgets/collection_dialogs.dart';

class MyCollectionsPage extends ConsumerWidget {
  const MyCollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(userCollectionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('المجموعات'),
        actions: [
          IconButton(
            tooltip: 'مجموعة جديدة',
            icon: const Icon(Icons.create_new_folder_outlined),
            onPressed: () => showCollectionEditor(context, ref),
          ),
        ],
      ),
      body: collections.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorPanel(message: friendlyError(e)),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.collections_bookmark_outlined,
                title: 'لا مجموعات بعد',
                message: 'رتّب قصائدك حسب الموضوع أو الشاعر أو المزاج.',
                action: FilledButton.icon(
                  onPressed: () => showCollectionEditor(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('أنشئ مجموعة'),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => FadeInEntry(
                  delay: Duration(milliseconds: 40 * i.clamp(0, 10)),
                  offset: 12,
                  child: _CollectionRow(collection: list[i]),
                ),
              ),
      ),
    );
  }
}

class _CollectionRow extends ConsumerWidget {
  const _CollectionRow({required this.collection});
  final CollectionEntity collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = CollectionColors.accent(collection.colorValue);
    final firstCard = collection.cardIds.isEmpty ? null : ref.watch(cardByIdProvider(collection.cardIds.last));
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.collection(collection.id)),
        child: Row(
          children: [
            Container(width: 6, height: 96, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(collection.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('${collection.cardIds.length} بطاقة',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            if (firstCard != null)
              Padding(
                padding: const EdgeInsets.all(10),
                child: SizedBox(height: 76, child: PoemCardPreview.fromCard(firstCard, rounded: true)),
              )
            else
              Padding(
                padding: const EdgeInsets.all(20),
                child: Icon(Icons.folder_open_outlined, color: color),
              ),
          ],
        ),
      ),
    );
  }
}
