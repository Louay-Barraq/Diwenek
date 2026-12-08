import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:diwenek/features/extraction/data/image_downscale.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint8List> _png(int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF13235B),
  );
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

Future<(int, int)> _size(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return (frame.image.width, frame.image.height);
}

void main() {
  testWidgets('caps the longest side and keeps the aspect ratio', (tester) async {
    await tester.runAsync(() async {
      final tall = await _png(1080, 2400);
      final out = await downscaleForAi(tall, mimeType: 'image/jpeg', maxSide: 1536);
      expect(out.mimeType, 'image/png');
      expect(await _size(out.bytes), (691, 1536));
    });
  });

  testWidgets('leaves small images untouched', (tester) async {
    await tester.runAsync(() async {
      final small = await _png(800, 600);
      final out = await downscaleForAi(small, mimeType: 'image/png', maxSide: 1536);
      expect(identical(out.bytes, small), isTrue);
      expect(out.mimeType, 'image/png');
    });
  });

  testWidgets('returns undecodable bytes unchanged', (tester) async {
    await tester.runAsync(() async {
      final junk = Uint8List.fromList([1, 2, 3, 4]);
      final out = await downscaleForAi(junk, mimeType: 'image/jpeg', maxSide: 1536);
      expect(identical(out.bytes, junk), isTrue);
      expect(out.mimeType, 'image/jpeg');
    });
  });
}
