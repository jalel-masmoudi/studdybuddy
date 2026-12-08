import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

class _MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late _MockStudyAiRepository repository;
  late GenerateFlashcards useCase;

  setUp(() {
    repository = _MockStudyAiRepository();
    useCase = GenerateFlashcards(repository);
  });

  final longNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Algorithms',
    content: 'C' * 205,
  );
  final cards = List<Flashcard>.generate(
    8,
    (index) => Flashcard(front: 'Term $index', back: 'Definition $index'),
  );

  test('returns 8 Flashcards on success', () async {
    when(() => repository.generateFlashcards(longNote))
        .thenAnswer((_) async => cards);

    final result = await useCase(longNote);

    expect(result, cards);
  });

  test(
    'throws ValidationFailure when note content is shorter than 200 chars',
    () async {
      const shortNote = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'Algorithms',
        content: 'Too short',
      );

      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    },
  );

  test('propagates AiFailure when generation fails', () async {
    when(() => repository.generateFlashcards(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));
  });
}
