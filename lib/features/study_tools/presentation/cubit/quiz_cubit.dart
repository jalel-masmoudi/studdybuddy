import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

/// Manages AI quiz generation, per-question answering, scoring, and retries.
class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  /// Generates a fresh 5-question quiz from [note].
  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) {
        return;
      }
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// Records an answer for the active question and updates score if correct.
  void selectOption(int index) {
    if (state.status != QuizStatus.inProgress || state.hasAnsweredCurrent) {
      return;
    }
    final question = state.currentQuestion;
    if (question == null) {
      return;
    }
    final nextScore = index == question.correctIndex
        ? state.score + 1
        : state.score;
    emit(
      QuizState(
        status: QuizStatus.inProgress,
        questions: state.questions,
        currentIndex: state.currentIndex,
        selectedOptionIndex: index,
        score: nextScore,
      ),
    );
  }

  /// Advances to the next question or completes the quiz after the last one.
  void nextQuestion() {
    if (state.status != QuizStatus.inProgress || !state.hasAnsweredCurrent) {
      return;
    }
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      emit(
        QuizState(
          status: QuizStatus.completed,
          questions: state.questions,
          currentIndex: state.currentIndex,
          selectedOptionIndex: state.selectedOptionIndex,
          score: state.score,
        ),
      );
      return;
    }
    emit(
      QuizState(
        status: QuizStatus.inProgress,
        questions: state.questions,
        currentIndex: nextIndex,
        selectedOptionIndex: null,
        score: state.score,
      ),
    );
  }

  /// Restarts the current set of questions from the beginning.
  void retrySameQuiz() {
    if (state.questions.isEmpty) {
      return;
    }
    emit(QuizState(status: QuizStatus.inProgress, questions: state.questions));
  }
}
