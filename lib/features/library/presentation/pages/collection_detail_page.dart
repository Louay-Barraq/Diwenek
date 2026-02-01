import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/library/presentation/providers/card_provider.dart';
import 'package:diwenek/features/library/presentation/providers/collection_provider.dart';
import 'package:diwenek/core/constants/app_colors.dart';

class CollectionDetailPage extends ConsumerWidget {
  final CollectionEntity collection;

  const CollectionDetailPage({super.key, required this.collection});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We watch userCollections to get live updates for this specific collection (like name changes)
    final collections = ref.watch(userCollectionsProvider).valueOrNull ?? [];
    final currentCollection = collections.firstWhere(
      (c) => c.id == collection.id,
      orElse: () => collection,
    );
    
    final allCardsAsync = ref.watch(userCardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentCollection.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showRenameDialog(context, ref, currentCollection),
            tooltip: 'تغيير الاسم',
          ),
        ],
      ),
      body: allCardsAsync.when(
        data: (allCards) {
          final collectionCards = allCards
              .where((card) => currentCollection.cardIds.contains(card.id))
              .toList();

          if (collectionCards.isEmpty) {
            return _buildEmptyState(context);
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: collectionCards.length,
            itemBuilder: (context, index) {
              final card = collectionCards[index];
              return _buildCollectionCardItem(context, ref, card, currentCollection);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildCollectionCardItem(
      BuildContext context, WidgetRef ref, PoemCardEntity card, CollectionEntity collection) {
    return InkWell(
      onTap: () => context.pushNamed('cardDetail', extra: card),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Color(card.backgroundColorValue),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Hero(
              tag: 'card_${card.id}',
              child: Material(
                type: MaterialType.transparency,
                child: Stack(
                  children: [
                     if (card.showPoet && card.poetName != null && card.poetName!.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Text(
                            card.poetName!,
                            style: GoogleFonts.cairo(
                              fontSize: 8,
                              color: Color(card.textColorValue).withOpacity(0.5),
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: Text(
                          card.poemText,
                          textAlign: TextAlign.center,
                          maxLines: 6,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.getFont(
                            card.fontName == 'أميري' ? 'Amiri' : 
                            card.fontName == 'شهرزاد' ? 'Scheherazade New' : 
                            card.fontName == 'نسخ' ? 'Noto Naskh Arabic' : 'Cairo',
                            fontSize: 10,
                            color: Color(card.textColorValue),
                            fontWeight: card.isBold ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Remove button
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.red),
                onPressed: () => _confirmRemoveFromCollection(context, ref, card, collection),
                tooltip: 'إزالة من المجموعة',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref, CollectionEntity currentCollection) {
    final controller = TextEditingController(text: currentCollection.name);
    Color selectedColor = currentCollection.colorValue != null 
        ? Color(currentCollection.colorValue!) 
        : AppColors.presets[0];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('تعديل المجموعة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'الاسم الجديد'),
                ),
                const SizedBox(height: 24),
                const Text('تغيير اللون'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppColors.presets.map((color) {
                    final isSelected = selectedColor.value == color.value;
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)] : null,
                        ),
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  final updated = CollectionEntity(
                    id: currentCollection.id,
                    uid: currentCollection.uid,
                    name: newName,
                    cardIds: currentCollection.cardIds,
                    createdAt: currentCollection.createdAt,
                    colorValue: selectedColor.value,
                  );
                  ref.read(collectionRepositoryProvider).saveCollection(updated);
                }
                Navigator.pop(context);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRemoveFromCollection(
      BuildContext context, WidgetRef ref, PoemCardEntity card, CollectionEntity collection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إزالة من المجموعة'),
        content: const Text('هل أنت متأكد من إزالة هذه البطاقة من المجموعة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              ref.read(collectionRepositoryProvider).removeCardFromCollection(
                    collection.uid,
                    collection.id,
                    card.id,
                  );
              Navigator.pop(context);
            },
            child: const Text('إزالة', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.style_outlined, size: 64, color: Theme.of(context).dividerColor),
          const SizedBox(height: 16),
          Text(
            'لا توجد بطاقات في هذه المجموعة بعد',
            style: GoogleFonts.cairo(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}
