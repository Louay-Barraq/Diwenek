/// Product limits for the free tier and AI inputs.
abstract final class AppLimits {
  /// Free AI extractions (images, frames, links) per day.
  static const freeDailyExtractions = 3;

  /// Maximum video length accepted for extraction.
  static const maxVideoSeconds = 90;
  static const maxVideoDuration = Duration(seconds: maxVideoSeconds);

  /// Videos up to this size are sent inline; larger ones go through
  /// Cloud Storage.
  static const inlineVideoMaxBytes = 15 * 1024 * 1024;

  /// Hard cap on uploaded video size.
  static const maxVideoBytes = 100 * 1024 * 1024;

  /// Maximum frames the user can pick from a video.
  static const maxFrames = 6;

  /// Longest side of a picked image sent to the AI. Gemini bills images by
  /// 768 px tile, so 1536 px keeps a phone screenshot at ~2 tiles instead
  /// of 6+, while verse text stays easily legible.
  static const maxImageSide = 1536.0;

  /// Longest side of a captured video frame. On-screen verses are large, so
  /// 1024 px is plenty and keeps each frame to ~2 tiles.
  static const maxFrameSide = 1024;

  /// JPEG quality for images and frames sent to the AI.
  static const aiJpegQuality = 85;
}
