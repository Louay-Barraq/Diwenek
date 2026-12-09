import 'dart:io';
import 'dart:typed_data';

import 'package:diwenek/features/extraction/presentation/providers/extraction_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each source starts on its first step with two honest steps', () {
    for (final input in [ImageInput(File('a.jpg')), FramesInput([Uint8List(1)]), VideoInput(File('a.mp4'))]) {
      final p = ExtractionProgress.start(input);
      expect(p.current, 0);
      expect(p.steps, hasLength(2));
    }
  });

  test('advance moves to the next step and keeps the input', () {
    final input = ImageInput(File('a.jpg'));
    final p = ExtractionProgress.start(input).advance();
    expect(p.current, 1);
    expect(p.input, same(input));
  });

  test('state is loading only while progress exists', () {
    expect(const ExtractionState().isLoading, isFalse);
    expect(ExtractionState(progress: ExtractionProgress.start(ImageInput(File('a.jpg')))).isLoading, isTrue);
  });
}
