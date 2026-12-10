import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Brand moment while we make sure a (possibly anonymous) user exists.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final results = await Future.wait([
      ref.read(authRepositoryProvider).ensureSignedIn(),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    if (!mounted) return;
    final signedIn = results.first as bool;
    context.go(signedIn ? Routes.home : Routes.auth);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    // Light status bar icons on the ink background, in either theme.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
      backgroundColor: BrandColors.ink,
      body: Center(
        child: FadeTransition(
          opacity: reduceMotion ? const AlwaysStoppedAnimation(1) : fade,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo_paper.png', width: 120, height: 120),
              const SizedBox(height: 12),
              Image.asset('assets/images/wordmark_paper.png', height: 44),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
