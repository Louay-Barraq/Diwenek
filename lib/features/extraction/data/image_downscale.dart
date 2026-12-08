import 'dart:typed_data';
import 'dart:ui' as ui;

/// Shrinks [bytes] so the longest side is at most [maxSide], keeping the
/// aspect ratio. Images that are already small enough (or can't be decoded)
/// are returned unchanged with their original [mimeType].
///
/// Gemini bills images per 768 px tile, so capping the size of shared
/// screenshots (which can arrive at full device resolution) cuts the cost of
/// each extraction several times without hurting legibility.
Future<({Uint8List bytes, String mimeType})> downscaleForAi(
  Uint8List bytes, {
  required String mimeType,
  required double maxSide,
}) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final w = descriptor.width, h = descriptor.height;
    final longest = w > h ? w : h;
    if (longest <= maxSide) return (bytes: bytes, mimeType: mimeType);

    final scale = maxSide / longest;
    final codec = await descriptor.instantiateCodec(
      targetWidth: (w * scale).round(),
      targetHeight: (h * scale).round(),
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    if (data == null) return (bytes: bytes, mimeType: mimeType);
    return (bytes: data.buffer.asUint8List(), mimeType: 'image/png');
  } catch (_) {
    return (bytes: bytes, mimeType: mimeType);
  } finally {
    descriptor?.dispose();
    buffer?.dispose();
  }
}
