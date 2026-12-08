import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

/// Picks a video from the gallery. Returns null if cancelled.
Future<File?> pickVideoFromGallery(BuildContext context) async {
  try {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    return picked == null ? null : File(picked.path);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح المعرض. تحقّق من الأذونات.')),
      );
    }
    return null;
  }
}

/// Inline video player with play/pause and a seek bar.
class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required this.controller, this.onSeek});
  final VideoPlayerController controller;
  final ValueChanged<Duration>? onSeek;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_tick);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_tick);
    super.dispose();
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  static String _fmt(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(1, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final value = c.value;
    final total = value.duration.inMilliseconds.toDouble();
    final pos = value.position.inMilliseconds.toDouble().clamp(0, total == 0 ? 1 : total).toDouble();
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: ColoredBox(
              color: Colors.black,
              child: Center(
                child: AspectRatio(
                  aspectRatio: value.aspectRatio == 0 ? 9 / 16 : value.aspectRatio,
                  child: GestureDetector(
                    onTap: () => value.isPlaying ? c.pause() : c.play(),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(c),
                        if (!value.isPlaying)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Text(_fmt(value.position), style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
              Expanded(
                child: Slider(
                  value: pos,
                  max: total == 0 ? 1 : total,
                  onChanged: (v) {
                    final d = Duration(milliseconds: v.round());
                    c.seekTo(d);
                    widget.onSeek?.call(d);
                  },
                ),
              ),
              Text(_fmt(value.duration)),
            ],
          ),
        ),
      ],
    );
  }
}
