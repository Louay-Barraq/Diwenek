import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_limits.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../paywall/presentation/pro_providers.dart';
import '../../data/image_downscale.dart';
import '../../data/link_preview_service.dart';
import '../../data/poetry_ai_service.dart';
import '../../data/usage_quota_service.dart';
import '../../domain/entities/poem_entity.dart';

final poetryAiServiceProvider = Provider<PoetryAiService>((ref) => PoetryAiService());
final usageQuotaServiceProvider = Provider<UsageQuotaService>((ref) => UsageQuotaService());
final linkPreviewServiceProvider = Provider<LinkPreviewService>((ref) => LinkPreviewService());

/// Free extractions left today (ignored for Pro users).
final remainingExtractionsProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(usageQuotaServiceProvider).watchRemaining(uid);
});

/// What the user wants to extract poetry from.
sealed class ExtractionInput {
  const ExtractionInput();
}

class ImageInput extends ExtractionInput {
  final File file;
  const ImageInput(this.file);
}

class FramesInput extends ExtractionInput {
  final List<Uint8List> frames;
  const FramesInput(this.frames);
}

class VideoInput extends ExtractionInput {
  final File file;
  const VideoInput(this.file);
}

class LinkInput extends ExtractionInput {
  final LinkPreview preview;
  const LinkInput(this.preview);
}

/// The visible steps of an extraction, in order.
@immutable
class ExtractionProgress {
  const ExtractionProgress({required this.input, required this.steps, this.current = 0});

  final ExtractionInput input;
  final List<String> steps;

  /// Index of the step in progress.
  final int current;

  ExtractionProgress advance() => ExtractionProgress(input: input, steps: steps, current: current + 1);

  /// Honest per-source steps: preparing the input, then the AI call (which
  /// reads the verses and splits sadr from ajuz in one pass).
  factory ExtractionProgress.start(ExtractionInput input) => ExtractionProgress(
        input: input,
        steps: switch (input) {
          ImageInput() => const ['تجهيز الصورة', 'قراءة الأبيات وفصل الشطرين'],
          FramesInput() => const ['تجهيز اللقطات', 'قراءة الأبيات وحذف التكرار'],
          VideoInput() => const ['تجهيز المقطع', 'الاستماع إلى الإلقاء وقراءة الأبيات'],
          LinkInput() => const ['قراءة المنشور', 'استخراج الأبيات من الوصف والغلاف'],
        },
      );
}

@immutable
class ExtractionState {
  final ExtractionProgress? progress;
  final String? error;
  final bool needsPro;

  const ExtractionState({this.progress, this.error, this.needsPro = false});

  bool get isLoading => progress != null;
}

class ExtractionController extends Notifier<ExtractionState> {
  /// Bumped by [cancel]; a running extraction whose token no longer matches
  /// discards its result.
  int _token = 0;

  @override
  ExtractionState build() => const ExtractionState();

  void clearError() => state = const ExtractionState();

  /// Abandons the running extraction. Its result is dropped and any free
  /// extraction it used is refunded.
  void cancel() {
    if (!state.isLoading) return;
    _token++;
    state = const ExtractionState();
  }

  /// Runs an extraction. Returns the poem, or null on failure or cancel
  /// (see [state]).
  Future<PoemEntity?> extract(ExtractionInput input) async {
    if (state.isLoading) return null;
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      state = const ExtractionState(error: 'يرجى الانتظار حتى يكتمل تسجيل الدخول.');
      return null;
    }
    final isPro = ref.read(purchasesServiceProvider).isPro;
    final ai = ref.read(poetryAiServiceProvider);
    final quota = ref.read(usageQuotaServiceProvider);
    final token = ++_token;
    bool cancelled() => token != _token;
    var consumed = false;

    var progress = ExtractionProgress.start(input);
    state = ExtractionState(progress: progress);
    try {
      if (input is VideoInput && !isPro) throw const ProRequiredException();
      if (!isPro && input is! VideoInput) {
        await quota.consume(uid);
        consumed = true;
      }

      final Future<PoemEntity> request;
      switch (input) {
        case ImageInput(:final file):
          final image = await _prepareImage(file);
          if (cancelled()) throw const _Cancelled();
          progress = progress.advance();
          state = ExtractionState(progress: progress);
          request = ai.fromImage(image.bytes, mimeType: image.mimeType);
        case FramesInput(:final frames):
          progress = progress.advance();
          state = ExtractionState(progress: progress);
          request = ai.fromFrames(frames);
        case VideoInput(:final file):
          progress = progress.advance();
          state = ExtractionState(progress: progress);
          request = ai.fromVideo(file, uid: uid);
        case LinkInput(:final preview):
          progress = progress.advance();
          state = ExtractionState(progress: progress);
          request = ai.fromCaption(caption: preview.caption, author: preview.author, thumbnail: preview.thumbnail);
      }
      final poem = await request;
      if (cancelled()) throw const _Cancelled();

      if (poem.isEmpty && consumed) {
        // Nothing found: don't charge the user for it.
        await quota.refund(uid);
        consumed = false;
      }
      state = const ExtractionState();
      return poem;
    } on _Cancelled {
      if (consumed) await quota.refund(uid);
      return null;
    } catch (e, st) {
      if (consumed) await quota.refund(uid);
      if (cancelled()) return null;
      debugPrint('Extraction failed: $e\n$st');
      state = ExtractionState(
        error: friendlyError(e),
        needsPro: e is ProRequiredException || e is QuotaExceededException,
      );
      return null;
    }
  }

  /// Reads the image and caps its size before sending it, whatever its
  /// source (picker, camera or another app's share sheet).
  Future<({Uint8List bytes, String mimeType})> _prepareImage(File file) async => downscaleForAi(
        await file.readAsBytes(),
        mimeType: PoetryAiService.imageMimeType(file.path),
        maxSide: AppLimits.maxImageSide,
      );
}

class _Cancelled implements Exception {
  const _Cancelled();
}

final extractionControllerProvider =
    NotifierProvider<ExtractionController, ExtractionState>(ExtractionController.new);
