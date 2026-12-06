import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repository;
  late GetNote useCase;

  setUp(() {
    repository = _MockNotesRepository();
    useCase = GetNote(repository);
  });

  const note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Model',
    content: 'Seven layers',
  );

  test('returns Note on success', () async {
    when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async => note);

    final result = await useCase(subjectId: 's1', noteId: 'n1');

    expect(result, note);
  });

  test('propagates NotFoundFailure when note does not exist', () async {
    when(() => repository.getNote(subjectId: 's1', noteId: 'missing'))
        .thenThrow(const NotFoundFailure('This note was deleted'));

    await expectLater(
      () => useCase(subjectId: 's1', noteId: 'missing'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
