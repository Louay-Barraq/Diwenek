import 'package:flutter/painting.dart';

/// Font families bundled in `assets/fonts` (no runtime downloads, so
/// exported cards always render identically, even offline).
abstract final class AppFonts {
  static const ui = 'Cairo';
  static const display = 'Amiri';
  static const brand = 'ArefRuqaa';

  static TextStyle cairo({double? fontSize, FontWeight? fontWeight, Color? color, double? height}) =>
      TextStyle(fontFamily: ui, fontSize: fontSize, fontWeight: fontWeight, color: color, height: height);

  static TextStyle amiri({double? fontSize, FontWeight? fontWeight, Color? color, double? height}) =>
      TextStyle(fontFamily: display, fontSize: fontSize, fontWeight: fontWeight, color: color, height: height);
}

/// A font offered in the card designer. [id] is the Arabic label persisted
/// in Firestore (`fontName`), so it must never change for existing fonts.
class CardFont {
  final String id;
  final String family;
  final bool isPro;

  const CardFont(this.id, this.family, {this.isPro = false});

  static const all = <CardFont>[
    CardFont('أميري', 'Amiri'),
    CardFont('كايرو', 'Cairo'),
    CardFont('شهرزاد', 'ScheherazadeNew', isPro: true),
    CardFont('نسخ', 'NotoNaskhArabic', isPro: true),
    CardFont('رقعة', 'ArefRuqaa', isPro: true),
    CardFont('كوفي', 'ReemKufi', isPro: true),
    CardFont('لطيف', 'Lateef', isPro: true),
  ];

  static CardFont byId(String id) =>
      all.firstWhere((f) => f.id == id, orElse: () => all.first);

  static String familyFor(String id) => byId(id).family;
}
