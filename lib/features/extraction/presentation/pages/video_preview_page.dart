import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../config/routes/app_router.dart';
import '../../../../core/constants/app_limits.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../providers/extraction_controller.dart';
import '../widgets/extraction_progress_view.dart';
import '../widgets/extraction_runner.dart';
import '../widgets/video_source.dart';

/// Flow A/B: a video picked from the gallery or shared from another app.
/// Gemini listens to the recitation and reads on-screen verses.
class VideoPreviewPage extends ConsumerStatefulWidget {
  const VideoPreviewPage({super.key, this.initialFile});
  final File? initialFile;

  @override
  ConsumerState<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends ConsumerState<VideoPreviewPage> {
  File? _file;
  VideoPlayerController? _controller;
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (widget.initialFile != null) _load(widget.initialFile!);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final file = await pickVideoFromGallery(context);
    if (file != null) await _load(file);
  }

  Future<void> _load(File file) async {
    await _controller?.dispose();
    final controller = VideoPlayerController.file(file);
    setState(() {
      _file = file;
      _controller = null;
      _problem = null;
    });
    try {
      await controller.initialize();
    } catch (_) {
      if (mounted) setState(() => _problem = 'تعذّر تشغيل هذا المقطع. جرّب مقطعاً آخر.');
      return;
    }
    final size = await file.length();
    String? problem;
    if (controller.value.duration > AppLimits.maxVideoDuration + const Duration(seconds: 1)) {
      problem = 'المقطع أطول من ${AppLimits.maxVideoDuration.inSeconds} ثانية. '
          'قصّه من المعرض، أو اختر لقطات منه بدلاً من ذلك.';
    } else if (size > AppLimits.maxVideoBytes) {
      problem = 'حجم المقطع كبير جداً. اختر مقطعاً أقصر.';
    }
    if (!mounted) {
      controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionControllerProvider);
    final isPro = ref.watch(isProProvider).value ?? false;
    final ready = _controller != null && _problem == null;

    return Scaffold(
      appBar: AppBar(leading: const NavBackButton(), leadingWidth: NavBackButton.width, title: const Text('استخراج من فيديو')),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _controller != null
                        ? VideoPreview(controller: _controller!)
                        : _file != null && _problem == null
                            ? const Center(child: CircularProgressIndicator())
                            : EmptyState(
                                icon: Icons.video_library_outlined,
                                title: 'اختر مقطعاً فيه إلقاء شعري',
                                message: 'احفظ الفيديو من تيك توك أو إنستغرام ثم اختره هنا، '
                                    'أو شاركه مباشرةً إلى ديوانك. الحد الأقصى ${AppLimits.maxVideoDuration.inSeconds} ثانية.',
                              ),
                  ),
                  if (_problem != null) ...[
                    const SizedBox(height: 12),
                    ErrorPanel(
                      message: _problem!,
                      actionLabel: _file != null ? 'اختيار لقطات من المقطع' : null,
                      onAction: _file == null ? null : () => context.pushReplacement(Routes.frames, extra: _file!.path),
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: state.isLoading ? null : _pick,
                    icon: const Icon(Icons.video_library_outlined),
                    label: Text(_file == null ? 'اختيار مقطع من المعرض' : 'اختيار مقطع آخر'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: !ready || state.isLoading
                        ? null
                        : () {
                            _controller?.pause();
                            runExtraction(
                              context,
                              ref,
                              VideoInput(_file!),
                              emptyHint: 'لم نسمع أو نقرأ أبياتاً في هذا المقطع. '
                                  'جرّب «لقطات من فيديو» واختر اللحظات التي تظهر فيها الأبيات.',
                            );
                          },
                    icon: const Icon(Icons.auto_awesome),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('استخراج الأبيات'),
                        if (!isPro) ...[const SizedBox(width: 8), const ProBadge()],
                      ],
                    ),
                  ),
                  if (_file != null && _problem == null)
                    TextButton(
                      onPressed: () => context.pushReplacement(Routes.frames, extra: _file!.path),
                      child: const Text('أو اختر لقطات محددة من المقطع'),
                    ),
                ],
              ),
            ),
          ),
          if (state.progress case final progress?)
            ExtractionProgressView(
              progress: progress,
              onCancel: ref.read(extractionControllerProvider.notifier).cancel,
            ),
        ],
      ),
    );
  }
}
