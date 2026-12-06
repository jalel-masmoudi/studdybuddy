import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

class _MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late _MockStudyAiRepository repository;
  late GenerateQuiz useCase;

  setUp(() {
    repository = _MockStudyAiRepository();
    useCase = GenerateQuiz(repository);
  });

  final longNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP/IP',
    content: 'B' * 210,
  );
  const shortNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Short',
    content: 'Too short',
  );
  final questions = List<QuizQuestion>.generate(
    5,
    (index) => QuizQuestion(
      question: 'Question $index?',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      explanation: 'A is correct.',
    ),
  );

  test('returns 5 QuizQuestions on success', () async {
    when(() => repository.generateQuiz(longNote))
        .thenAnswer((_) async => questions);

    final result = await useCase(longNote);

    expect(result, questions);
  });

  test('throws ValidationFailure for notes under 200 chars', () async {
    await expectLater(
      () => useCase(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.generateQuiz(shortNote));
  });

  test('propagates AiFailure when repository fails', () async {
    when(() => repository.generateQuiz(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));
  });
}
