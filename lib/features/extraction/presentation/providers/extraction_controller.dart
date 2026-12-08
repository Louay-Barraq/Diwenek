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

@immutable
class ExtractionState {
  final bool isLoading;
  final String? stage;
  final String? error;
  final bool needsPro;

  const ExtractionState({this.isLoading = false, this.stage, this.error, this.needsPro = false});
}

class ExtractionController extends Notifier<ExtractionState> {
  @override
  ExtractionState build() => const ExtractionState();

  void clearError() => state = const ExtractionState();

  /// Runs an extraction. Returns the poem, or null on failure (see [state]).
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
    var consumed = false;

    state = ExtractionState(isLoading: true, stage: _stageFor(input));
    try {
      if (input is VideoInput && !isPro) throw const ProRequiredException();
      if (!isPro && input is! VideoInput) {
        await quota.consume(uid);
        consumed = true;
      }

      final poem = switch (input) {
        ImageInput(:final file) => await _fromImage(ai, file),
        FramesInput(:final frames) => await ai.fromFrames(frames),
        VideoInput(:final file) => await ai.fromVideo(file, uid: uid),
        LinkInput(:final preview) => await ai.fromCaption(
            caption: preview.caption,
            author: preview.author,
            thumbnail: preview.thumbnail,
          ),
      };

      if (poem.isEmpty && consumed) {
        // Nothing found: don't charge the user for it.
        await quota.refund(uid);
        consumed = false;
      }
      state = const ExtractionState();
      return poem;
    } catch (e, st) {
      if (consumed) await quota.refund(uid);
      debugPrint('Extraction failed: $e\n$st');
      state = ExtractionState(
        error: friendlyError(e),
        needsPro: e is ProRequiredException || e is QuotaExceededException,
      );
      return null;
    }
  }

  static String _stageFor(ExtractionInput input) => switch (input) {
        ImageInput() => 'جارٍ قراءة الأبيات من الصورة...',
        FramesInput() => 'جارٍ قراءة الأبيات من اللقطات...',
        VideoInput() => 'جارٍ الاستماع إلى المقطع واستخراج الأبيات...',
        LinkInput() => 'جارٍ تحليل المنشور...',
      };

  /// Reads the image and caps its size before sending it, whatever its
  /// source (picker, camera or another app's share sheet).
  Future<PoemEntity> _fromImage(PoetryAiService ai, File file) async {
    final img = await downscaleForAi(
      await file.readAsBytes(),
      mimeType: PoetryAiService.imageMimeType(file.path),
      maxSide: AppLimits.maxImageSide,
    );
    return ai.fromImage(img.bytes, mimeType: img.mimeType);
  }
}

final extractionControllerProvider =
    NotifierProvider<ExtractionController, ExtractionState>(ExtractionController.new);
