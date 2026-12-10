import 'entities/poem_card_entity.dart';

/// Arabic diacritics (tashkeel), tatweel and Quranic marks, ignored when
/// matching so "قفا نبك" finds "قِفا نَبْكِ".
final _diacritics = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

/// Folds text for search: no diacritics, unified alef/yaa/taa marbuta forms.
String normalizeArabic(String input) => input
    .replaceAll(_diacritics, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase()
    .trim();

/// Cards whose verses or poet match [query]. An empty query returns all.
List<PoemCardEntity> searchCards(List<PoemCardEntity> cards, String query) {
  final q = normalizeArabic(query);
  if (q.isEmpty) return cards;
  final terms = q.split(RegExp(r'\s+'));
  return cards.where((card) {
    final haystack = normalizeArabic([
      card.poemText,
      for (final v in card.verses) '${v.sadr} ${v.ajuz}',
      card.poetName ?? '',
    ].join(' '));
    return terms.every(haystack.contains);
  }).toList();
}
