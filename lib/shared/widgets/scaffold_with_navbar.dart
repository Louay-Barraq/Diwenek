import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/routes/app_router.dart';
import '../../features/share_intent/share_intent_service.dart';
import '../../features/extraction/data/link_preview_service.dart';

class MainScaffoldWithNavBar extends ConsumerWidget {
  const MainScaffoldWithNavBar({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  void _handleShare(BuildContext context, WidgetRef ref) {
    final payload = ref.read(pendingShareProvider.notifier).take();
    if (payload == null) return;
    switch (payload) {
      case SharedVideo(:final path):
        context.push(Routes.video, extra: path);
      case SharedImage(:final path):
        context.push(Routes.image, extra: path);
      case SharedText(:final text):
        if (LinkPreviewService.extractUrl(text) != null) context.push(Routes.link, extra: text);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Content shared from TikTok/Gallery opens the right import screen.
    ref.listen<SharedPayload?>(pendingShareProvider, (_, next) {
      if (next != null) WidgetsBinding.instance.addPostFrameCallback((_) => _handleShare(context, ref));
    });
    if (ref.read(pendingShareProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleShare(context, ref));
    }

    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        tooltip: 'إضافة قصيدة',
        onPressed: () => context.push(Routes.add),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark_rounded),
              label: 'المجموعات'),
          NavigationDestination(icon: Icon(Icons.style_outlined), selectedIcon: Icon(Icons.style_rounded), label: 'بطاقاتي'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'حسابي'),
        ],
      ),
    );
  }
}
