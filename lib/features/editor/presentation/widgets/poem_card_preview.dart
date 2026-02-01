import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PoemCardPreview extends StatelessWidget {
  final String poemText;
  final String fontName;
  final double fontSize;
  final TextAlign textAlign;
  final Color backgroundColor;
  final Color textColor;
  final Color watermarkColor;
  final double aspectRatio;
  final bool enableSmartLayout;
  final bool isBold;
  final double lineSpacing;
  final String? poetName;
  final bool showPoet;

  const PoemCardPreview({
    super.key,
    required this.poemText,
    required this.fontName,
    required this.fontSize,
    this.textAlign = TextAlign.center,
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF1A1A1A),
    this.aspectRatio = 4 / 5, 
    this.watermarkColor = Colors.grey,
    this.enableSmartLayout = false,
    this.isBold = false,
    this.lineSpacing = 1.6,
    this.poetName,
    this.showPoet = false,
  });

  TextStyle get _textStyle {
    switch (fontName) {
      case 'أميري':
        return GoogleFonts.amiri();
      case 'شهرزاد':
        return GoogleFonts.scheherazadeNew();
      case 'نسخ':
        return GoogleFonts.notoNaskhArabic();
      case 'كايرو':
        return GoogleFonts.cairo();
      default:
        return GoogleFonts.amiri();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Corner Accents (Decorative)
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade300, width: 2),
                    left: BorderSide(color: Colors.grey.shade300, width: 2),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300, width: 2),
                    right: BorderSide(color: Colors.grey.shade300, width: 2),
                  ),
                ),
              ),
            ),

            // Poem Text
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: enableSmartLayout
                    ? _buildSmartLayout(context)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: poemText.split('\n').map((line) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.0 * lineSpacing),
                            child: Text(
                              line.trim(),
                              textAlign: textAlign,
                              style: _textStyle.copyWith(
                                fontSize: fontSize,
                                color: textColor,
                                height: 1.4,
                                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ),

            // Poet Name (Top Center)
            if (showPoet && poetName != null && poetName!.isNotEmpty)
              Positioned(
                top: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    poetName!,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: watermarkColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

            // Watermark / Footer (Bottom Center)
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'ديوانك',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: watermarkColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSmartLayout(BuildContext context) {
    // 1. Split into verses
    final verses = poemText.split('\n');
    final isVertical = aspectRatio < 0.8; // 9:16 is ~0.56, 3:4 is 0.75. 4:5 is 0.8.

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: verses.map((verse) {
        // 2. Identify Hemistiches (Split by double space, tab, or common separators)
        final parts = verse.split(RegExp(r'\s{3,}|\t|\s{2,}')); 

        if (parts.length < 2) {
          // Single part verse, just render text
          return Padding(
            padding: EdgeInsets.only(bottom: 12.0 * lineSpacing),
            child: Text(
              verse.trim(),
              textAlign: TextAlign.center,
              style: _textStyle.copyWith(
                fontSize: fontSize,
                color: textColor,
                height: 1.4,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }

        // We have Sadr and Ajuz
        final sadr = parts[0].trim();
        final ajuz = parts[1].trim();

        if (isVertical) {
          // STACKED LAYOUT (for 9:16)
          return Padding(
            padding: EdgeInsets.only(bottom: 16.0 * lineSpacing),
            child: Column(
              children: [
                Text(
                  sadr,
                  textAlign: TextAlign.center,
                  style: _textStyle.copyWith(
                      fontSize: fontSize,
                      color: textColor,
                      height: 1.4,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                ),
                Text(
                  ajuz,
                  textAlign: TextAlign.center,
                  style: _textStyle.copyWith(
                      fontSize: fontSize,
                      color: textColor,
                      height: 1.4,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                ),
              ],
            ),
          );
        } else {
          // SIDE-BY-SIDE LAYOUT (Standard) - Equal 50-50 width
          return Padding(
            padding: EdgeInsets.only(bottom: 8.0 * lineSpacing),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sadr,
                    textAlign: TextAlign.center,
                    style: _textStyle.copyWith(
                        fontSize: fontSize,
                        color: textColor,
                        height: 1.4,
                        fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                  ),
                ),
                SizedBox(width: fontSize * 0.5),
                Expanded(
                  child: Text(
                    ajuz,
                    textAlign: TextAlign.center,
                    style: _textStyle.copyWith(
                        fontSize: fontSize,
                        color: textColor,
                        height: 1.4,
                        fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                  ),
                ),
              ],
            ),
          );
        }
      }).toList(),
    );
  }
}
