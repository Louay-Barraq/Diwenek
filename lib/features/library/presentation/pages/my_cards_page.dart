import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:diwenek/features/auth/presentation/providers/auth_provider.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/library/presentation/providers/card_provider.dart';
import 'package:diwenek/features/library/presentation/providers/collection_provider.dart';
import 'package:diwenek/features/library/data/repositories/collection_repository.dart';
import 'package:diwenek/shared/widgets/animations/fade_in_entry.dart';

class MyCardsPage extends ConsumerWidget {
  const MyCardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userCardsAsync = ref.watch(userCardsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('بطاقاتي'),
        centerTitle: true,
      ),
      body: userCardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
        data: (cards) {
          if (cards.isEmpty) return _buildEmptyState(context);
          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final card = cards[index];
              return FadeInEntry(
                delay: Duration(milliseconds: 100 * index),
                child: _buildCardItem(context, ref, card),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCardItem(BuildContext context, WidgetRef ref, PoemCardEntity card) {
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
                            fontSize: 12,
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
            // Actions
            Positioned(
              top: 4,
              right: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_box_outlined, size: 20, color: Colors.blue),
                    onPressed: () => _showAddToCollectionDialog(context, ref, card),
                    tooltip: 'إضافة لمجموعة',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                    onPressed: () => _confirmDelete(context, ref, card),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddToCollectionDialog(BuildContext context, WidgetRef ref, PoemCardEntity card) {
    final collectionsAsync = ref.read(userCollectionsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة لمجموعة'),
        content: collectionsAsync.when(
          data: (collections) => collections.isEmpty 
            ? const Text('لا توجد مجموعات. قم بإنشاء واحدة أولاً.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: collections.length,
                  itemBuilder: (context, index) {
                    final coll = collections[index];
                    final isInColl = coll.cardIds.contains(card.id);
                    return ListTile(
                      title: Text(coll.name),
                      trailing: isInColl ? const Icon(Icons.check_circle, color: Colors.green) : null,
                      onTap: () {
                        if (!isInColl) {
                          ref.read(collectionRepositoryProvider).addCardToCollection(coll.uid, coll.id, card.id);
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('حدث خطأ'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, PoemCardEntity card) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف البطاقة'),
        content: const Text('هل أنت متأكد من حذف هذه البطاقة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              ref.read(poemCardRepositoryProvider).deleteCard(card.uid, card.id);
              Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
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
          Icon(Icons.style_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'لا توجد بطاقات بعد',
            style: GoogleFonts.cairo(
              fontSize: 18,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
