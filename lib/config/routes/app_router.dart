import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/editor/presentation/pages/card_customization_page.dart';
import '../../features/extraction/domain/entities/poem_entity.dart';
import '../../features/extraction/presentation/pages/add_content_page.dart';
import '../../features/extraction/presentation/pages/frame_picker_page.dart';
import '../../features/extraction/presentation/pages/image_preview_page.dart';
import '../../features/extraction/presentation/pages/link_import_page.dart';
import '../../features/extraction/presentation/pages/poem_editor_page.dart';
import '../../features/extraction/presentation/pages/video_preview_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/library/presentation/pages/card_detail_page.dart';
import '../../features/library/presentation/pages/collection_detail_page.dart';
import '../../features/library/presentation/pages/my_cards_page.dart';
import '../../features/library/presentation/pages/my_collections_page.dart';
import '../../features/paywall/presentation/paywall_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../shared/widgets/scaffold_with_navbar.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Notifies GoRouter when auth changes without recreating the router.
class _AuthRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

abstract final class Routes {
  static const splash = '/splash';
  static const auth = '/auth';
  static const home = '/';
  static const collections = '/collections';
  static const cards = '/my-cards';
  static const profile = '/profile';
  static const add = '/add';
  static const image = '/add/image';
  static const video = '/add/video';
  static const frames = '/add/frames';
  static const link = '/add/link';
  static const editor = '/editor';
  static const design = '/design';
  static const paywall = '/pro';
  static String card(String id) => '/card/$id';
  static String collection(String id) => '/collection/$id';
}

/// Arguments for the card designer.
class DesignArgs {
  final PoemEntity? poem;
  final String? existingCardId;
  const DesignArgs({this.poem, this.existingCardId});
}

Page<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: child,
      ),
    );

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen(authStateProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final loc = state.matchedLocation;
      if (loc == Routes.splash || auth.isLoading) return null;
      final signedIn = auth.value != null;
      if (!signedIn && loc != Routes.auth) return Routes.auth;
      return null;
    },
    errorBuilder: (context, state) => const HomePage(),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: Routes.auth,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => _fade(state, const AuthPage()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainScaffoldWithNavBar(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.collections, builder: (_, _) => const MyCollectionsPage()),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.cards, builder: (_, _) => const MyCardsPage())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfilePage())]),
        ],
      ),
      GoRoute(
        path: Routes.add,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => _fade(state, const AddContentPage()),
      ),
      GoRoute(
        path: Routes.image,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) {
          final path = state.extra as String?;
          return _fade(state, ImagePreviewPage(initialFile: path != null ? File(path) : null));
        },
      ),
      GoRoute(
        path: Routes.video,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) {
          final path = state.extra as String?;
          return _fade(state, VideoPreviewPage(initialFile: path != null ? File(path) : null));
        },
      ),
      GoRoute(
        path: Routes.frames,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) {
          final path = state.extra as String?;
          return _fade(state, FramePickerPage(initialFile: path != null ? File(path) : null));
        },
      ),
      GoRoute(
        path: Routes.link,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => _fade(state, LinkImportPage(initialText: state.extra as String?)),
      ),
      GoRoute(
        path: Routes.editor,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (_, state) => state.extra is PoemEntity ? null : Routes.home,
        pageBuilder: (_, state) => _fade(state, PoemEditorPage(poem: state.extra! as PoemEntity)),
      ),
      GoRoute(
        path: Routes.design,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (_, state) => state.extra is DesignArgs ? null : Routes.home,
        pageBuilder: (_, state) {
          final args = state.extra! as DesignArgs;
          return _fade(state, CardCustomizationPage(initialPoem: args.poem, existingCardId: args.existingCardId));
        },
      ),
      GoRoute(
        path: '/card/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => _fade(state, CardDetailPage(cardId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/collection/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) =>
            _fade(state, CollectionDetailPage(collectionId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: Routes.paywall,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => MaterialPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: PaywallPage(reason: state.extra as String?),
        ),
      ),
    ],
  );
});
