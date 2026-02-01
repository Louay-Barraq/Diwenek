import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/library/presentation/pages/my_cards_page.dart';
import '../../features/library/presentation/pages/my_collections_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/extraction/presentation/pages/add_content_page.dart';
import '../../features/extraction/presentation/pages/image_preview_page.dart';
import '../../features/extraction/presentation/pages/video_preview_page.dart';
import '../../features/extraction/presentation/pages/extraction_result_page.dart';
import '../../features/extraction/presentation/pages/poem_editor_page.dart';
import '../../features/extraction/domain/entities/poem_entity.dart';
import '../../features/editor/presentation/pages/card_customization_page.dart';
import '../../features/auth/presentation/pages/auth_page.dart';
import 'package:diwenek/features/library/presentation/pages/card_detail_page.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';
import 'package:diwenek/features/library/domain/entities/collection_entity.dart';
import 'package:diwenek/features/library/presentation/pages/collection_detail_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../shared/widgets/scaffold_with_navbar.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
final _shellNavigatorCardsKey = GlobalKey<NavigatorState>(debugLabel: 'shellCards');
final _shellNavigatorCollectionsKey = GlobalKey<NavigatorState>(debugLabel: 'shellCollections');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    redirect: (context, state) {
      if (authState.isLoading || authState.hasError) return null;

      final isAuth = authState.valueOrNull != null;
      final isAuthPage = state.matchedLocation == '/auth';
      final isSplashPage = state.matchedLocation == '/splash';

      if (isSplashPage) return null; // Let splash handle its own timing

      if (!isAuth && !isAuthPage) return '/auth';
      if (isAuth && isAuthPage) return '/';

      return null;
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),

      // Auth Page
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const AuthPage(),
      ),

      // Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Tab 1: Home
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          // Tab 2: My Collections
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCollectionsKey,
            routes: [
              GoRoute(
                path: '/collections',
                name: 'collections',
                builder: (context, state) => const MyCollectionsPage(),
              ),
            ],
          ),
          // Tab 3: My Cards
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCardsKey,
            routes: [
              GoRoute(
                path: '/my-cards',
                name: 'myCards',
                builder: (context, state) => const MyCardsPage(),
              ),
            ],
          ),
          // Tab 4: Profile
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // Full Screen Routes (Parent Navigator)
      GoRoute(
        path: '/add-content',
        name: 'addContent',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AddContentPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.1), // Slight slide up
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/image-preview',
        name: 'imagePreview',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ImagePreviewPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/video-preview',
        name: 'videoPreview',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const VideoPreviewPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/extraction-result',
        name: 'extractionResult',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ExtractionResultPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0), // Slide from right (RTL natural flow)
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/poem-editor',
        name: 'poemEditor',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: PoemEditorPage(
            poem: state.extra as PoemEntity,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/card-customization',
        name: 'cardCustomization',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final extras = state.extra as Map<String, dynamic>?;
          return CustomTransitionPage(
            key: state.pageKey,
            child: CardCustomizationPage(
              initialPoem: extras?['initialPoem'] as PoemEntity?,
              initialPoemText: extras?['initialPoemText'] as String?,
              existingCard: extras?['existingCard'] as PoemCardEntity?,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
      GoRoute(
        path: '/card-detail',
        name: 'cardDetail',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: CardDetailPage(
            card: state.extra as PoemCardEntity,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/collection-detail',
        name: 'collectionDetail',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: CollectionDetailPage(
            collection: state.extra as CollectionEntity,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      ),
    ],
  );
});