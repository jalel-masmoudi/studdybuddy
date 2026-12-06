import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

class _MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late _MockGenerateQuiz generateQuiz;

  setUp(() {
    generateQuiz = _MockGenerateQuiz();
  });

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Model',
    content: 'A' * 220,
  );
  final questions = List<QuizQuestion>.generate(
    5,
    (index) => QuizQuestion(
      question: 'Question $index?',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 1,
      explanation: 'B is correct.',
    ),
  );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, inProgress] on success',
    build: () {
      when(() => generateQuiz(note)).thenAnswer((_) async => questions);
      return QuizCubit(generateQuiz);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.inProgress, questions: questions),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, failure] on AiFailure',
    build: () {
      when(() => generateQuiz(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return QuizCubit(generateQuiz);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      QuizState(status: QuizStatus.loading),
      QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'tracks right/wrong score and completes after answering 5 questions',
    build: () => QuizCubit(generateQuiz),
    seed: () => QuizState(status: QuizStatus.inProgress, questions: questions),
    act: (cubit) {
      cubit.selectOption(1); // right -> 1
      cubit.nextQuestion();
      cubit.selectOption(0); // wrong -> 1
      cubit.nextQuestion();
      cubit.selectOption(1); // right -> 2
      cubit.nextQuestion();
      cubit.selectOption(1); // right -> 3
      cubit.nextQuestion();
      cubit.selectOption(2); // wrong -> 3
      cubit.nextQuestion();
    },
    verify: (cubit) {
      expect(cubit.state.status, QuizStatus.completed);
      expect(cubit.state.score, 3);
    },
  );

  blocTest<QuizCubit, QuizState>(
    'retrySameQuiz resets index, selection, and score while keeping questions',
    build: () => QuizCubit(generateQuiz),
    seed: () => QuizState(
      status: QuizStatus.completed,
      questions: questions,
      currentIndex: 4,
      selectedOptionIndex: 1,
      score: 4,
    ),
    act: (cubit) => cubit.retrySameQuiz(),
    expect: () => [
      QuizState(
        status: QuizStatus.inProgress,
        questions: questions,
        currentIndex: 0,
        selectedOptionIndex: null,
        score: 0,
      ),
    ],
  );
}
