import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';

class _MockStudyAiRepository extends Mock implements StudyAiRepository {}

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockStudyAiRepository aiRepository;
  late _MockNotesRepository notesRepository;
  late SummarizeNote useCase;

  setUp(() {
    aiRepository = _MockStudyAiRepository();
    notesRepository = _MockNotesRepository();
    useCase = SummarizeNote(aiRepository, notesRepository);
  });

  final longNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Model',
    content: 'A' * 220,
  );
  const shortNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Short',
    content: 'Too short',
  );

  test('generates summary and saves it on the note', () async {
    const summary = '- Point 1\n- Point 2\n- Point 3';
    when(() => aiRepository.summarize(longNote))
        .thenAnswer((_) async => summary);
    when(
      () => notesRepository.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: summary,
      ),
    ).thenAnswer((_) async {});

    final result = await useCase(longNote);

    expect(result, summary);
    verify(() => aiRepository.summarize(longNote)).called(1);
    verify(
      () => notesRepository.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: summary,
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when note is shorter than 200 characters',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => aiRepository.summarize(shortNote));
    },
  );

  test('propagates AiFailure and does not save when AI fails', () async {
    when(() => aiRepository.summarize(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notesRepository.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });
}
