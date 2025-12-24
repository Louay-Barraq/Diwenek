import 'package:equatable/equatable.dart';
import 'card_entity.dart';
import 'poem_entity.dart';

class CardDetails extends Equatable {
  final CardEntity card;
  final PoemEntity poem;

  const CardDetails({
    required this.card,
    required this.poem,
  });

  @override
  List<Object?> get props => [card, poem];
}
