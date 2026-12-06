import 'package:equatable/equatable.dart';

/// AI-generated active recall flashcard with front prompt and concise answer.
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
