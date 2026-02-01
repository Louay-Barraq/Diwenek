import 'package:equatable/equatable.dart';
import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';

class PoemCardEntity extends Equatable {
  final String id;
  final String uid;
  final String poemText;
  final List<Verse> verses;
  final String fontName;
  final double fontSize;
  final int backgroundColorValue;
  final int textColorValue;
  final double aspectRatio;
  final bool enableSmartLayout;
  final bool isBold;
  final double lineSpacing;
  final DateTime createdAt;
  final String? poetName;
  final bool showPoet;

  const PoemCardEntity({
    required this.id,
    required this.uid,
    required this.poemText,
    required this.verses,
    required this.fontName,
    required this.fontSize,
    required this.backgroundColorValue,
    required this.textColorValue,
    required this.aspectRatio,
    required this.enableSmartLayout,
    required this.isBold,
    required this.lineSpacing,
    required this.createdAt,
    this.poetName,
    this.showPoet = false,
  });

  @override
  List<Object?> get props => [
        id,
        uid,
        poemText,
        verses,
        fontName,
        fontSize,
        backgroundColorValue,
        textColorValue,
        aspectRatio,
        enableSmartLayout,
        isBold,
        lineSpacing,
        createdAt,
        poetName,
        showPoet
      ];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'poemText': poemText,
      'verses': verses.map((v) => {'sadr': v.sadr, 'ajuz': v.ajuz}).toList(),
      'fontName': fontName,
      'fontSize': fontSize,
      'backgroundColorValue': backgroundColorValue,
      'textColorValue': textColorValue,
      'aspectRatio': aspectRatio,
      'enableSmartLayout': enableSmartLayout,
      'isBold': isBold,
      'lineSpacing': lineSpacing,
      'createdAt': createdAt.toIso8601String(),
      'poetName': poetName,
      'showPoet': showPoet,
    };
  }

  factory PoemCardEntity.fromMap(Map<String, dynamic> map) {
    return PoemCardEntity(
      id: map['id'] ?? '',
      uid: map['uid'] ?? '',
      poemText: map['poemText'] ?? '',
      verses: (map['verses'] as List?)
              ?.map((v) => Verse(sadr: v['sadr'] ?? '', ajuz: v['ajuz'] ?? ''))
              .toList() ??
          [],
      fontName: map['fontName'] ?? 'أميري',
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 22.0,
      backgroundColorValue: map['backgroundColorValue'] ?? 0xFFFFFFFF,
      textColorValue: map['textColorValue'] ?? 0xFF1A1A1A,
      aspectRatio: (map['aspectRatio'] as num?)?.toDouble() ?? 0.8,
      enableSmartLayout: map['enableSmartLayout'] ?? true,
      isBold: map['isBold'] ?? false,
      lineSpacing: (map['lineSpacing'] as num?)?.toDouble() ?? 1.6,
      createdAt: DateTime.parse(map['createdAt']),
      poetName: map['poetName'],
      showPoet: map['showPoet'] ?? false,
    );
  }
}
