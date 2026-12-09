import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/routes/app_router.dart';
import '../../../core/constants/app_limits.dart';
import '../domain/entities/poem_entity.dart';

/// The ways to add a poem, shared by the add sheet and the home shortcuts.
enum AddSource {
  image(
    title: 'صورة أو لقطة شاشة',
    shortTitle: 'صورة',
    subtitle: 'من المعرض أو الكاميرا',
    icon: Icons.image_outlined,
  ),
  video(
    title: 'مقطع فيديو',
    shortTitle: 'فيديو',
    subtitle: 'نستمع إلى الإلقاء، حتى ${AppLimits.maxVideoSeconds} ثانية',
    icon: Icons.videocam_outlined,
    isPro: true,
  ),
  frames(
    title: 'لقطات من فيديو',
    shortTitle: 'لقطات',
    subtitle: 'اختر اللحظات التي تظهر فيها الأبيات',
    icon: Icons.grid_view_rounded,
  ),
  link(
    title: 'رابط يوتيوب أو تيك توك',
    shortTitle: 'رابط',
    subtitle: 'نقرأ العنوان والصورة المصغّرة',
    icon: Icons.link_rounded,
  ),
  manual(
    title: 'كتابة يدوية',
    shortTitle: 'كتابة',
    subtitle: 'اكتب الأبيات بنفسك',
    icon: Icons.edit_outlined,
  );

  const AddSource({
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.icon,
    this.isPro = false,
  });

  final String title;
  final String shortTitle;
  final String subtitle;
  final IconData icon;
  final bool isPro;

  /// Opens the screen for this source.
  void open(GoRouter router) => switch (this) {
        AddSource.image => router.push(Routes.image),
        AddSource.video => router.push(Routes.video),
        AddSource.frames => router.push(Routes.frames),
        AddSource.link => router.push(Routes.link),
        AddSource.manual => router.push(Routes.editor, extra: const PoemEntity(verses: [])),
      };
}
