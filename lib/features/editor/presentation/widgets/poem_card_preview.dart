import 'package:flutter/material.dart';

import '../../../../core/constants/app_fonts.dart';
import '../../../extraction/domain/entities/poem_entity.dart';
import '../../../library/domain/entities/poem_card_entity.dart';

/// Renders a poetry card at a fixed design width and scales it to fit, so
/// thumbnails, the editor preview and exported images all look identical.
class PoemCardPreview extends StatelessWidget {
  final List<Verse> verses;
  final String fontName;
  final double fontSize;
  final Color backgroundColor;
  final Color textColor;
  final double aspectRatio;
  final bool enableSmartLayout;
  final bool isBold;
  final double lineSpacing;
  final String? poetName;
  final bool showPoet;
  final bool showWatermark;
  final bool rounded;

  /// Logical width the card is laid out at before scaling.
  static const designWidth = 360.0;

  const PoemCardPreview({
    super.key,
    required this.verses,
    required this.fontName,
    required this.fontSize,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF1C1B22),
    this.aspectRatio = 4 / 5,
    this.enableSmartLayout = true,
    this.isBold = false,
    this.lineSpacing = 1.6,
    this.poetName,
    this.showPoet = false,
    this.showWatermark = true,
    this.rounded = true,
  });

  factory PoemCardPreview.fromCard(PoemCardEntity card, {bool showWatermark = false, bool rounded = true}) {
    return PoemCardPreview(
      verses: card.verses.isNotEmpty ? card.verses : versesFromText(card.poemText),
      fontName: card.fontName,
      fontSize: card.fontSize,
      backgroundColor: Color(card.backgroundColorValue),
      textColor: Color(card.textColorValue),
      aspectRatio: card.aspectRatio,
      enableSmartLayout: card.enableSmartLayout,
      isBold: card.isBold,
      lineSpacing: card.lineSpacing,
      poetName: card.poetName,
      showPoet: card.showPoet,
      showWatermark: showWatermark,
      rounded: rounded,
    );
  }

  /// Legacy cards stored text as "sadr   ajuz" lines.
  static List<Verse> versesFromText(String text) {
    return text
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .map((line) {
          final parts = line.split(RegExp(r'\s{2,}|\t|\s\*\s|\s…\s'));
          return parts.length >= 2
              ? Verse(sadr: parts.first.trim(), ajuz: parts.sublist(1).join(' ').trim())
              : Verse(sadr: line.trim(), ajuz: '');
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final height = designWidth / aspectRatio;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(rounded ? 18 : 0),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: designWidth,
            height: height,
            child: _CardBody(card: this),
          ),
        ),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.card});
  final PoemCardPreview card;

  TextStyle get _verseStyle => TextStyle(
        fontFamily: CardFont.familyFor(card.fontName),
        fontSize: card.fontSize,
        color: card.textColor,
        height: 1.5,
        fontWeight: card.isBold ? FontWeight.w700 : FontWeight.w400,
      );

  @override
  Widget build(BuildContext context) {
    final accent = card.textColor.withValues(alpha: 0.28);
    final stacked = card.aspectRatio < 0.7;
    final hasPoet = card.showPoet && (card.poetName?.trim().isNotEmpty ?? false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: card.backgroundColor,
        child: Stack(
          children: [
            Positioned(top: 18, right: 18, child: _Corner(color: accent, top: true)),
            Positioned(bottom: 18, left: 18, child: _Corner(color: accent, top: false)),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(30, 44, 30, hasPoet || card.showWatermark ? 64 : 44),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: PoemCardPreview.designWidth - 60,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final v in card.verses)
                            Padding(
                              padding: EdgeInsets.only(bottom: 6.0 * card.lineSpacing),
                              child: _verse(v, stacked),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (hasPoet || card.showWatermark)
              Positioned(
                left: 0,
                right: 0,
                bottom: 22,
                child: Column(
                  children: [
                    if (hasPoet)
                      Text(
                        '— ${card.poetName!.trim()} —',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 14,
                          color: card.textColor.withValues(alpha: 0.75),
                        ),
                      ),
                    if (card.showWatermark)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'ديوانك',
                          style: TextStyle(
                            fontFamily: AppFonts.display,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: card.textColor.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _verse(Verse v, bool stacked) {
    final style = _verseStyle;
    final ajuz = v.ajuz.trim();
    if (!card.enableSmartLayout || ajuz.isEmpty) {
      final text = ajuz.isEmpty ? v.sadr : '${v.sadr}   ${v.ajuz}';
      return Text(text, textAlign: TextAlign.center, style: style);
    }
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(v.sadr, textAlign: TextAlign.right, style: style),
          Text(ajuz, textAlign: TextAlign.left, style: style),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(v.sadr, textAlign: TextAlign.center, style: style)),
        SizedBox(width: card.fontSize * 0.6),
        Expanded(child: Text(ajuz, textAlign: TextAlign.center, style: style)),
      ],
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.color, required this.top});
  final Color color;
  final bool top;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: color, width: 1.5);
    return SizedBox(
      width: 34,
      height: 34,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: top ? Border(top: side, right: side) : Border(bottom: side, left: side),
        ),
      ),
    );
  }
}
