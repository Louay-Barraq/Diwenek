import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../extraction/presentation/widgets/add_poem_sheet.dart';
import '../providers/library_providers.dart';
import '../widgets/card_grid.dart';
import '../widgets/collection_dialogs.dart';
import '../widgets/collection_row.dart';

/// Library tab: every card, or the collections, behind one segmented control.
class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(libraryViewProvider);
    final cardCount = ref.watch(userCardsProvider).value?.length;
    final collectionCount = ref.watch(userCollectionsProvider).value?.length;
    String withCount(String label, int? n) => n == null ? label : '$label · $n';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
              sliver: SliverList.list(
                children: [
                  LargeTitleHeader(
                    title: 'المكتبة',
                    trailing: CircleIconButton(
                      icon: Icons.add_rounded,
                      label: 'أضف قصيدة',
                      style: CircleIconButtonStyle.prominent,
                      onPressed: () => showAddPoemSheet(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (view == LibraryView.cards) ...[
                    const _SearchField(),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  SegmentedControl<LibraryView>(
                    segments: [
                      (LibraryView.cards, withCount('البطاقات', cardCount)),
                      (LibraryView.collections, withCount('المجموعات', collectionCount)),
                    ],
                    selected: view,
                    onChanged: ref.read(libraryViewProvider.notifier).show,
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, AppSpacing.xxxl),
              sliver: switch (view) {
                LibraryView.cards => const _CardsView(),
                LibraryView.collections => const _CollectionsView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return TextField(
      onChanged: ref.read(libraryQueryProvider.notifier).update,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث في الأبيات والشعراء',
        filled: true,
        fillColor: c.fill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.control), borderSide: BorderSide.none),
      ),
    );
  }
}

class _CardsView extends ConsumerWidget {
  const _CardsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(filteredCardsProvider);
    final searching = ref.watch(libraryQueryProvider).trim().isNotEmpty;
    return cards.when(
      loading: () => const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => SliverToBoxAdapter(child: ErrorPanel(message: friendlyError(e))),
      data: (list) {
        if (list.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: searching
                ? const EmptyState(icon: Icons.search_off_rounded, title: 'لا نتائج', message: 'جرّب كلمة أخرى أو اسم شاعر.')
                : EmptyState(
                    icon: Icons.style_outlined,
                    title: 'لا بطاقات بعد',
                    message: 'كل بيت تحفظه يصبح بطاقة هنا، جاهزة للمشاركة.',
                    action: FilledButton.icon(
                      onPressed: () => showAddPoemSheet(context),
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('أضف قصيدة'),
                    ),
                  ),
          );
        }
        return CardGrid(cards: list);
      },
    );
  }
}

class _CollectionsView extends ConsumerWidget {
  const _CollectionsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(userCollectionsProvider);
    return collections.when(
      loading: () => const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => SliverToBoxAdapter(child: ErrorPanel(message: friendlyError(e))),
      data: (list) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupedSection(
                children: [
                  for (final collection in list) CollectionRow(collection: collection),
                  GroupedRow(
                    title: '+ مجموعة جديدة',
                    accent: true,
                    showChevron: false,
                    onTap: () => showCollectionEditor(context, ref),
                  ),
                ],
              ),
              if (list.isEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'رتّب قصائدك حسب الموضوع أو الشاعر أو المزاج، مثل «الحكمة» أو «الغزل».',
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
