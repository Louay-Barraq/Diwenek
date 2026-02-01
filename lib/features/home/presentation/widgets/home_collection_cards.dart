import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:diwenek/features/library/presentation/providers/collection_provider.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../../shared/widgets/animations/scale_button.dart';
import '../../../../core/constants/app_colors.dart';

class HomeCollectionCards extends ConsumerWidget {
  const HomeCollectionCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionsAsync = ref.watch(userCollectionsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: collectionsAsync.when(
        loading: () => const Center(child: LinearProgressIndicator()),
        error: (_, __) => const SizedBox(),
        data: (collections) {
          final displayCollections = collections.take(2).toList();
          
          if (displayCollections.isEmpty) return const SizedBox();

          return Row(
            children: displayCollections.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final color = AppColors.getCollectionColor(item);
              final accentColor = AppColors.getCollectionAccent(item);

              return Expanded(
                child: FadeInEntry(
                  delay: Duration(milliseconds: 100 * index),
                  child: ScaleButton(
                    onPressed: () => context.pushNamed('collectionDetail', extra: item),
                    child: Container(
                      height: 120,
                      margin: const EdgeInsets.symmetric(horizontal: 8.0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.name,
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.cardIds.length} بطاقة',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              color: accentColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
