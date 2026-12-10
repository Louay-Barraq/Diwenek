import 'package:diwenek/core/constants/app_colors.dart';
import 'package:diwenek/features/editor/domain/card_style.dart';
import 'package:diwenek/features/editor/presentation/providers/card_design_controller.dart';
import 'package:diwenek/features/extraction/domain/entities/poem_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  test('long poems start at a smaller size', () {
    expect(CardStyle.forNewPoem(verseCount: 3, hasPoet: true).fontSize, 22);
    expect(CardStyle.forNewPoem(verseCount: 8, hasPoet: true).fontSize, 18);
    expect(CardStyle.forNewPoem(verseCount: 12, hasPoet: false).fontSize, 15);
    expect(CardStyle.forNewPoem(verseCount: 1, hasPoet: false).showPoet, isFalse);
  });

  test('copyWith clamps size and spacing to the slider ranges', () {
    const style = CardStyle();
    expect(style.copyWith(fontSize: 99).fontSize, CardStyle.maxFontSize);
    expect(style.copyWith(lineSpacing: 0).lineSpacing, CardStyle.minSpacing);
  });

  test('a dark background switches the text to a readable colour', () {
    expect(const CardStyle().withBackground(BrandColors.ink).textColor, BrandColors.paper);
    expect(const CardStyle().withBackground(BrandColors.paper).textColor, BrandColors.text);
  });

  test('stored ratios snap to the nearest preset', () {
    expect(CardRatio.nearest(1), CardRatio.square);
    expect(CardRatio.nearest(0.79), CardRatio.post);
    expect(CardRatio.nearest(0.5), CardRatio.story);
  });

  test('a card round-trips through CardStyle', () {
    final card = testCard();
    expect(CardStyle.fromCard(card).fontId, card.fontName);
    expect(CardStyle.fromCard(card).ratio.value, card.aspectRatio);
  });

  test('toCard joins verses and hides the poet when there is none', () {
    final state = CardDesignState(
      verses: const [Verse(sadr: 'أ', ajuz: 'ب'), Verse(sadr: 'ج', ajuz: '')],
      style: const CardStyle(showPoet: true),
    );
    final card = state.toCard(uid: 'u', id: 'x', now: DateTime(2026));
    expect(card.poemText, 'أ   ب\nج');
    expect(card.showPoet, isFalse);
    expect(card.aspectRatio, CardRatio.post.value);
  });
}
