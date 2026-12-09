import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:diwenek/features/library/domain/entities/poem_card_entity.dart';

/// A minimal card for tests.
PoemCardEntity testCard({
  String id = 'c1',
  List<Verse> verses = const [Verse(sadr: 'صدر', ajuz: 'عجز')],
  String? poet,
}) =>
    PoemCardEntity(
      id: id,
      uid: 'u1',
      poemText: verses.map((v) => '${v.sadr}   ${v.ajuz}').join('\n'),
      verses: verses,
      fontName: 'أميري',
      fontSize: 22,
      backgroundColorValue: 0xFFF7F2E7,
      textColorValue: 0xFF13235B,
      aspectRatio: 0.8,
      enableSmartLayout: true,
      isBold: false,
      lineSpacing: 1.6,
      createdAt: DateTime.utc(2026, 12, 1),
      poetName: poet,
      showPoet: poet != null,
    );
