import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/routes/app_router.dart';
import '../../features/extraction/data/link_preview_service.dart';
import '../../features/share_intent/share_intent_service.dart';
import 'ui/ui.dart';

/// The three-tab shell. Also routes content shared from other apps (TikTok,
/// the gallery) to the matching import screen.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    AppTabItem(label: 'الرئيسية', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    AppTabItem(label: 'المكتبة', icon: Icons.auto_stories_outlined, selectedIcon: Icons.auto_stories_rounded),
    AppTabItem(label: 'حسابي', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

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
    ref.listen<SharedPayload?>(pendingShareProvider, (_, next) {
      if (next != null) WidgetsBinding.instance.addPostFrameCallback((_) => _handleShare(context, ref));
    });
    if (ref.read(pendingShareProvider) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handleShare(context, ref));
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppTabBar(
        items: _tabs,
        currentIndex: navigationShell.currentIndex,
        onTap: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
      ),
    );
  }
}
