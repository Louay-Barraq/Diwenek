import 'package:flutter/foundation.dart';

/// A single verse (bayt) made of two hemistichs: sadr and ajuz.
@immutable
class Verse {
  final String sadr;
  final String ajuz;

  const Verse({required this.sadr, required this.ajuz});

  factory Verse.fromJson(Map<String, dynamic> json) => Verse(
        sadr: (json['sadr'] as String? ?? '').trim(),
        ajuz: (json['ajuz'] as String? ?? '').trim(),
      );

  Map<String, dynamic> toJson() => {'sadr': sadr, 'ajuz': ajuz};

  bool get isEmpty => sadr.trim().isEmpty && ajuz.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      other is Verse && other.sadr == sadr && other.ajuz == ajuz;

  @override
  int get hashCode => Object.hash(sadr, ajuz);
}

/// Where a poem was extracted from.
enum PoemSource { image, video, frames, link, manual }

@immutable
class PoemEntity {
  final List<Verse> verses;
  final String? title;
  final String? poet;
  final PoemSource source;

  /// Words the AI could not read with confidence, flagged for review.
  final Set<String> uncertainWords;

  const PoemEntity({
    required this.verses,
    this.title,
    this.poet,
    this.source = PoemSource.manual,
    this.uncertainWords = const {},
  });

  factory PoemEntity.fromJson(Map<String, dynamic> json,
      {PoemSource source = PoemSource.manual}) {
    String? clean(Object? v) {
      final s = (v as String?)?.trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return PoemEntity(
      verses: ((json['verses'] as List?) ?? const [])
          .whereType<Map>()
          .map((v) => Verse.fromJson(Map<String, dynamic>.from(v)))
          .where((v) => !v.isEmpty)
          .toList(),
      title: clean(json['title']),
      poet: clean(json['poet']),
      source: source,
      uncertainWords: ((json['uncertain'] as List?) ?? const [])
          .whereType<String>()
          .map((w) => w.trim())
          .where((w) => w.isNotEmpty)
          .toSet(),
    );
  }

  bool get isEmpty => verses.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is PoemEntity &&
      listEquals(other.verses, verses) &&
      other.title == title &&
      other.poet == poet &&
      other.source == source &&
      setEquals(other.uncertainWords, uncertainWords);

  @override
  int get hashCode => Object.hash(Object.hashAll(verses), title, poet, source, Object.hashAllUnordered(uncertainWords));
}
