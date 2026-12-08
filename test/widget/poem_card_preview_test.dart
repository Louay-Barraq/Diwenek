import 'package:diwenek/features/editor/presentation/widgets/poem_card_preview.dart';
import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 200, child: child))),
      );

  const verses = [
    Verse(sadr: 'الخيلُ والليلُ والبيداءُ تعرفني', ajuz: 'والسيفُ والرمحُ والقرطاسُ والقلمُ'),
  ];

  testWidgets('renders verses, poet and watermark', (tester) async {
    await tester.pumpWidget(host(const PoemCardPreview(
      verses: verses,
      fontName: 'أميري',
      fontSize: 22,
      poetName: 'المتنبي',
      showPoet: true,
    )));
    expect(find.text(verses.first.sadr), findsOneWidget);
    expect(find.text(verses.first.ajuz), findsOneWidget);
    expect(find.text('— المتنبي —'), findsOneWidget);
    expect(find.text('ديوانك'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides watermark for Pro and stacks on tall cards', (tester) async {
    await tester.pumpWidget(host(const PoemCardPreview(
      verses: verses,
      fontName: 'أميري',
      fontSize: 22,
      aspectRatio: 9 / 16,
      showWatermark: false,
    )));
    expect(find.text('ديوانك'), findsNothing);
    expect(find.byType(Row), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a fixed aspect ratio at any width', (tester) async {
    await tester.pumpWidget(host(const PoemCardPreview(verses: verses, fontName: 'أميري', fontSize: 22)));
    final size = tester.getSize(find.byType(PoemCardPreview));
    expect(size.width / size.height, closeTo(4 / 5, 0.01));
  });
}
