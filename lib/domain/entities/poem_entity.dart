import 'package:equatable/equatable.dart';

class PoemEntity extends Equatable {
  final String id;
  final String text;
  final String? author; // Optional author

  const PoemEntity({
    required this.id,
    required this.text,
    this.author,
  });

  @override
  List<Object?> get props => [id, text, author];
}
