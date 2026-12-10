import 'package:flutter/painting.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../library/domain/entities/poem_card_entity.dart';

/// Card proportions offered in the designer.
enum CardRatio {
  square('مربع', '١:١', 1),
  post('منشور', '٤:٥', 4 / 5),
  story('قصة', '٩:١٦', 9 / 16);

  const CardRatio(this.label, this.caption, this.value);

  final String label;
  final String caption;
  final double value;

  /// The preset closest to a stored ratio (older cards may have others).
  static CardRatio nearest(double ratio) =>
      values.reduce((a, b) => (a.value - ratio).abs() <= (b.value - ratio).abs() ? a : b);
}

/// Everything about how a card looks, independent of its verses.
class CardStyle {
  const CardStyle({
    this.fontId = 'أميري',
    this.fontSize = 22,
    this.background = BrandColors.paper,
    this.textColor = BrandColors.text,
    this.ratio = CardRatio.post,
    this.smartLayout = true,
    this.bold = false,
    this.lineSpacing = 1.6,
    this.showPoet = true,
  });

  static const minFontSize = 12.0;
  static const maxFontSize = 40.0;
  static const minSpacing = 0.8;
  static const maxSpacing = 3.0;

  final String fontId;
  final double fontSize;
  final Color background;
  final Color textColor;
  final CardRatio ratio;
  final bool smartLayout;
  final bool bold;
  final double lineSpacing;
  final bool showPoet;

  /// A starting style for a new poem: long poems start smaller so they fit.
  factory CardStyle.forNewPoem({required int verseCount, required bool hasPoet}) => CardStyle(
        fontSize: verseCount > 10
            ? 15
            : verseCount > 6
                ? 18
                : 22,
        showPoet: hasPoet,
      );

  factory CardStyle.fromCard(PoemCardEntity card) => CardStyle(
        fontId: card.fontName,
        fontSize: card.fontSize,
        background: Color(card.backgroundColorValue),
        textColor: Color(card.textColorValue),
        ratio: CardRatio.nearest(card.aspectRatio),
        smartLayout: card.enableSmartLayout,
        bold: card.isBold,
        lineSpacing: card.lineSpacing,
        showPoet: card.showPoet,
      );

  CardFont get font => CardFont.byId(fontId);

  CardStyle copyWith({
    String? fontId,
    double? fontSize,
    Color? background,
    Color? textColor,
    CardRatio? ratio,
    bool? smartLayout,
    bool? bold,
    double? lineSpacing,
    bool? showPoet,
  }) =>
      CardStyle(
        fontId: fontId ?? this.fontId,
        fontSize: (fontSize ?? this.fontSize).clamp(minFontSize, maxFontSize),
        background: background ?? this.background,
        textColor: textColor ?? this.textColor,
        ratio: ratio ?? this.ratio,
        smartLayout: smartLayout ?? this.smartLayout,
        bold: bold ?? this.bold,
        lineSpacing: (lineSpacing ?? this.lineSpacing).clamp(minSpacing, maxSpacing),
        showPoet: showPoet ?? this.showPoet,
      );

  /// A new background, with the text colour switched to stay readable.
  CardStyle withBackground(Color color) => copyWith(background: color, textColor: CardColors.onBackground(color));

  @override
  bool operator ==(Object other) =>
      other is CardStyle &&
      other.fontId == fontId &&
      other.fontSize == fontSize &&
      other.background == background &&
      other.textColor == textColor &&
      other.ratio == ratio &&
      other.smartLayout == smartLayout &&
      other.bold == bold &&
      other.lineSpacing == lineSpacing &&
      other.showPoet == showPoet;

  @override
  int get hashCode =>
      Object.hash(fontId, fontSize, background, textColor, ratio, smartLayout, bold, lineSpacing, showPoet);
}
