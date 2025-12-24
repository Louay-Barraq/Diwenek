import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../shared/providers/data_providers.dart';
import '../../../../shared/widgets/animations/fade_in_entry.dart';
import '../../../../domain/entities/card_details.dart';

class MyCardsPage extends ConsumerWidget {
  const MyCardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardDetailsAsync = ref.watch(allCardDetailsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('بطاقاتي'),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFE3E8F0),
            child: Text(
              'أ',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: Theme.of(context).colorScheme.onSurface,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: cardDetailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('حدث خطأ: $err')),
        data: (detailsList) {
          if (detailsList.isEmpty) return _buildEmptyState(context);
          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: detailsList.length,
            itemBuilder: (context, index) {
              final details = detailsList[index];
              return FadeInEntry(
                delay: Duration(milliseconds: 100 * index),
                child: _buildCardItem(context, details),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCardItem(BuildContext context, CardDetails details) {
    return Container(
      decoration: BoxDecoration(
        color: details.card.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          details.poem.text, // Using real data from PoemEntity
          textAlign: TextAlign.center,
          style: AppTheme.poetryBodyStyle.copyWith(
            fontSize: 14,
            height: 1.6,
            color: details.card.textColor,
            fontFamily: (details.card.fontName == 'Amiri') ? null : 'Cairo',
          ),
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
        ),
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
            style: TextStyle(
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
