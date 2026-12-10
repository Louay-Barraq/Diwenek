/// Arabic number agreement: 0, 1 and 2 have their own words, 3–10 take the
/// plural, and 11+ take the singular (as in "١١ بطاقة").
String arabicCount(
  int n, {
  required String zero,
  required String one,
  required String two,
  required String plural,
  required String singular,
}) =>
    switch (n) {
      0 => zero,
      1 => one,
      2 => two,
      >= 3 && <= 10 => '$n $plural',
      _ => '$n $singular',
    };

String cardCountLabel(int n, {String zero = 'لا بطاقات'}) =>
    arabicCount(n, zero: zero, one: 'بطاقة واحدة', two: 'بطاقتان', plural: 'بطاقات', singular: 'بطاقة');

String collectionCountLabel(int n) =>
    arabicCount(n, zero: 'لا مجموعات', one: 'مجموعة واحدة', two: 'مجموعتان', plural: 'مجموعات', singular: 'مجموعة');
