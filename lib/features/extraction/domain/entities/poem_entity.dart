import 'package:equatable/equatable.dart';

class Verse extends Equatable {
  final String sadr;
  final String ajuz;

  const Verse({required this.sadr, required this.ajuz});

  @override
  List<Object?> get props => [sadr, ajuz];

  // Helper to create from JSON
  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      sadr: json['sadr'] as String? ?? '',
      ajuz: json['ajuz'] as String? ?? '',
    );
  }
}

class PoemEntity extends Equatable {
  final List<Verse> verses;
  final String? title;
  final String? poet;

  const PoemEntity({
    required this.verses,
    this.title,
    this.poet,
  });

  @override
  List<Object?> get props => [verses, title, poet];
}
