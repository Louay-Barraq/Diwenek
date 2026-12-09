import 'dart:io';
import 'dart:typed_data';

import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail.dart';
import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constants/app_limits.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../shared/widgets/ui/ui.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../providers/extraction_controller.dart';
import '../widgets/extraction_progress_view.dart';
import '../widgets/extraction_runner.dart';
import '../widgets/video_source.dart';

/// Flow D: scrub a video and capture the frames where verses are written.
/// Frames go through the (cheaper) image pipeline and work for any length.
class FramePickerPage extends ConsumerStatefulWidget {
  const FramePickerPage({super.key, this.initialFile});
  final File? initialFile;

  @override
  ConsumerState<FramePickerPage> createState() => _FramePickerPageState();
}

class _FramePickerPageState extends ConsumerState<FramePickerPage> {
  final _thumbs = FcNativeVideoThumbnail();
  File? _file;
  VideoPlayerController? _controller;
  final _frames = <({Duration at, Uint8List bytes})>[];
  bool _capturing = false;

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
    final c = VideoPlayerController.file(file);
    setState(() {
      _file = file;
      _controller = null;
      _frames.clear();
    });
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
    } catch (_) {
      if (mounted) showAppSnack(context, 'تعذّر تشغيل هذا المقطع.', error: true);
    }
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || _file == null) return;
    if (_frames.length >= AppLimits.maxFrames) {
      showAppSnack(context, 'يمكنك اختيار ${AppLimits.maxFrames} لقطات كحد أقصى.');
      return;
    }
    await c.pause();
    setState(() => _capturing = true);
    try {
      final at = c.value.position;
      final size = c.value.size;
      // Scale by the longest side so vertical videos are capped too.
      const maxSide = AppLimits.maxFrameSide;
      final longest = size.width > size.height ? size.width : size.height;
      final scale = longest > 0 ? (maxSide / longest).clamp(0.1, 1.0) : 1.0;
      final bytes = await _thumbs.saveThumbnailToBytes(
        srcFile: _file!.path,
        width: size.width > 0 ? (size.width * scale).round() : maxSide,
        height: size.height > 0 ? (size.height * scale).round() : maxSide,
        format: 'jpeg',
        quality: AppLimits.aiJpegQuality,
        at: FcVideoThumbnailTime(at.inMilliseconds, FcVideoThumbnailTimeUnit.milliseconds),
      );
      if (bytes == null) throw Exception('no frame');
      setState(() => _frames.add((at: at, bytes: bytes)));
    } catch (_) {
      if (mounted) showAppSnack(context, 'تعذّر التقاط هذه اللقطة. جرّب موضعاً آخر.', error: true);
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(extractionControllerProvider);
    final isPro = ref.watch(isProProvider).value ?? false;
    final c = context.colors;
    final text = context.textStyles;

    return Scaffold(
      appBar: AppBar(leading: const NavBackButton(), leadingWidth: NavBackButton.width, title: const Text('لقطات من فيديو')),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _controller == null
                        ? EmptyState(
                            icon: Icons.burst_mode_outlined,
                            title: 'اختر مقطعاً ثم التقط اللحظات',
                            message: 'حرّك الشريط إلى اللحظة التي تظهر فيها الأبيات مكتوبة، '
                                'ثم اضغط «التقاط». يمكنك اختيار حتى ${AppLimits.maxFrames} لقطات.',
                            action: OutlinedButton.icon(
                              onPressed: _pick,
                              icon: const Icon(Icons.video_library_outlined),
                              label: const Text('اختيار مقطع'),
                            ),
                          )
                        : VideoPreview(controller: _controller!),
                  ),
                  if (_controller != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _capturing || state.isLoading ? null : _capture,
                            icon: const Icon(Icons.add_a_photo_outlined),
                            label: Text('التقاط (${_frames.length}/${AppLimits.maxFrames})'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: 'مقطع آخر',
                          onPressed: state.isLoading ? null : _pick,
                          icon: const Icon(Icons.video_library_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 84,
                      child: _frames.isEmpty
                          ? Center(
                              child: Text('لم تلتقط أي لقطة بعد',
                                  style: text.bodySmall?.copyWith(color: c.textSecondary)),
                            )
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _frames.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (context, i) => Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () => _controller?.seekTo(_frames[i].at),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.memory(_frames[i].bytes, width: 64, height: 84, fit: BoxFit.cover),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    top: 2,
                                    end: 2,
                                    child: InkWell(
                                      onTap: () => setState(() => _frames.removeAt(i)),
                                      child: const CircleAvatar(
                                        radius: 11,
                                        backgroundColor: Colors.black54,
                                        child: Icon(Icons.close, size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _frames.isEmpty || state.isLoading
                          ? null
                          : () => runExtraction(
                                context,
                                ref,
                                FramesInput(_frames.map((f) => f.bytes).toList()),
                              ),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('استخراج الأبيات من اللقطات'),
                    ),
                    const SizedBox(height: 8),
                    QuotaHint(isPro: isPro),
                  ],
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
