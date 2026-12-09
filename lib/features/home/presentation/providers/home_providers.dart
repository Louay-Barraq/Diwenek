import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/presentation/providers/library_providers.dart';
import '../../domain/daily_verse.dart';

/// Today's featured verse from the user's library.
final dailyVerseProvider = Provider<DailyVerse?>((ref) {
  final cards = ref.watch(userCardsProvider).value ?? const [];
  final collections = ref.watch(userCollectionsProvider).value ?? const [];
  return pickDailyVerse(cards, DateTime.now(), collections: collections);
});

/// Time-of-day greeting shown above the home title.
String greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 5) return 'ليلة شاعرية';
  if (h < 12) return 'صباح الشعر';
  if (h < 18) return 'طاب يومك';
  return 'مساء الشعر';
}
