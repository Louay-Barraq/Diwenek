import 'package:flutter/foundation.dart';

import '../../extraction/domain/entities/poem_entity.dart';
import '../../library/domain/entities/collection_entity.dart';
import '../../library/domain/entities/poem_card_entity.dart';

/// A verse from the user's own library, featured on the home screen.
@immutable
class DailyVerse {
  const DailyVerse({required this.verse, required this.cardId, this.poet, this.collectionName});

  final Verse verse;
  final String cardId;
  final String? poet;
  final String? collectionName;

  /// Plain text for sharing.
  String get shareText {
    final body = verse.ajuz.isEmpty ? verse.sadr : '${verse.sadr}\n${verse.ajuz}';
    return poet == null ? body : '$body\n— $poet';
  }
}

/// Picks the same verse all day and a different one each day, cycling
/// through every verse in the library. Returns null for an empty library.
DailyVerse? pickDailyVerse(
  List<PoemCardEntity> cards,
  DateTime day, {
  List<CollectionEntity> collections = const [],
}) {
  final pool = <(PoemCardEntity, Verse)>[];
  final ordered = [...cards]..sort((a, b) => a.id.compareTo(b.id));
  for (final card in ordered) {
    for (final verse in card.verses) {
      if (!verse.isEmpty) pool.add((card, verse));
    }
  }
  if (pool.isEmpty) return null;

  final dayNumber = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  final (card, verse) = pool[dayNumber % pool.length];
  final poet = card.poetName?.trim();
  String? collectionName;
  for (final c in collections) {
    if (c.cardIds.contains(card.id)) {
      collectionName = c.name;
      break;
    }
  }
  return DailyVerse(
    verse: verse,
    cardId: card.id,
    poet: (poet == null || poet.isEmpty) ? null : poet,
    collectionName: collectionName,
  );
}
