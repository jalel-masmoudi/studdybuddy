import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

/// Lifecycle status for the interactive quiz tab.
enum QuizStatus { initial, loading, inProgress, completed, failure }

/// Immutable state emitted by `QuizCubit`.
class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const <QuizQuestion>[],
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.score = 0,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final int score;
  final String? errorMessage;

  QuizQuestion? get currentQuestion =>
      currentIndex >= 0 && currentIndex < questions.length
      ? questions[currentIndex]
      : null;

  bool get hasAnsweredCurrent => selectedOptionIndex != null;

  @override
  List<Object?> get props => [
    status,
    questions,
    currentIndex,
    selectedOptionIndex,
    score,
    errorMessage,
  ];
}
