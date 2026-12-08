/// Product limits for the free tier and AI inputs.
abstract final class AppLimits {
  /// Free AI extractions (images, frames, links) per day.
  static const freeDailyExtractions = 3;

  /// Maximum video length accepted for extraction.
  static const maxVideoDuration = Duration(seconds: 90);

  /// Videos up to this size are sent inline; larger ones go through
  /// Cloud Storage.
  static const inlineVideoMaxBytes = 15 * 1024 * 1024;

  /// Hard cap on uploaded video size.
  static const maxVideoBytes = 100 * 1024 * 1024;

  /// Maximum frames the user can pick from a video.
  static const maxFrames = 6;
}
