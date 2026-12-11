import 'package:equatable/equatable.dart';

class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  /// Question or term.
  final String front;

  /// Answer, at most 30 words.
  final String back;

  @override
  List<Object?> get props => [front, back];
}
