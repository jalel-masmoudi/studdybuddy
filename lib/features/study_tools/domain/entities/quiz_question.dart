import 'package:equatable/equatable.dart';

/// AI-generated multiple-choice question with four options and an explanation.
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
