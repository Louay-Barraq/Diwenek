import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/widgets/common.dart';
import '../providers/library_providers.dart';
import '../widgets/card_grid.dart';

class MyCardsPage extends ConsumerWidget {
  const MyCardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(userCardsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقاتي')),
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorPanel(message: friendlyError(e)),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.style_outlined,
                title: 'لا بطاقات بعد',
                message: 'كل بيت تحفظه يصبح بطاقة هنا، جاهزة للمشاركة.',
                action: FilledButton.icon(
                  onPressed: () => context.push(Routes.add),
                  icon: const Icon(Icons.add),
                  label: const Text('أضف قصيدة'),
                ),
              )
            : CardGrid(cards: list),
      ),
    );
  }
}
