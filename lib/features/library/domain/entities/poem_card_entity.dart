import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/utils/date_parsing.dart';
import '../../../extraction/domain/entities/poem_entity.dart';

/// A designed poetry card. Only text + style are stored; the image is
/// re-rendered on demand so cards stay crisp and editable.
@immutable
class PoemCardEntity {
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'uid': uid,
        'poemText': poemText,
        'verses': verses.map((v) => v.toJson()).toList(),
        'fontName': fontName,
        'fontSize': fontSize,
        'backgroundColorValue': backgroundColorValue,
        'textColorValue': textColorValue,
        'aspectRatio': aspectRatio,
        'enableSmartLayout': enableSmartLayout,
        'isBold': isBold,
        'lineSpacing': lineSpacing,
        'createdAt': Timestamp.fromDate(createdAt),
        'poetName': poetName,
        'showPoet': showPoet,
      };

  factory PoemCardEntity.fromMap(Map<String, dynamic> map) {
    return PoemCardEntity(
      id: map['id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      poemText: map['poemText'] as String? ?? '',
      verses: ((map['verses'] as List?) ?? const [])
          .whereType<Map>()
          .map((v) => Verse.fromJson(Map<String, dynamic>.from(v)))
          .toList(),
      fontName: map['fontName'] as String? ?? 'أميري',
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 22.0,
      backgroundColorValue: (map['backgroundColorValue'] as num?)?.toInt() ?? 0xFFFFFFFF,
      textColorValue: (map['textColorValue'] as num?)?.toInt() ?? 0xFF1A1A1A,
      aspectRatio: (map['aspectRatio'] as num?)?.toDouble() ?? 0.8,
      enableSmartLayout: map['enableSmartLayout'] as bool? ?? true,
      isBold: map['isBold'] as bool? ?? false,
      lineSpacing: (map['lineSpacing'] as num?)?.toDouble() ?? 1.6,
      createdAt: parseFirestoreDate(map['createdAt']),
      poetName: map['poetName'] as String?,
      showPoet: map['showPoet'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PoemCardEntity && mapEquals(_comparable(other), _comparable(this));

  static Map<String, Object?> _comparable(PoemCardEntity c) {
    final m = c.toMap();
    m['verses'] = Object.hashAll(c.verses);
    m['createdAt'] = c.createdAt.microsecondsSinceEpoch;
    return m;
  }

  @override
  int get hashCode => Object.hash(id, uid, poemText, Object.hashAll(verses), fontName,
      fontSize, backgroundColorValue, textColorValue, aspectRatio, createdAt);
}
