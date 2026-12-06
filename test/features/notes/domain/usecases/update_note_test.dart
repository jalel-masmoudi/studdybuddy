import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repository;
  late UpdateNote useCase;

  setUp(() {
    repository = _MockNotesRepository();
    useCase = UpdateNote(repository);
  });

  test('trims title and delegates updateNote to repository', () async {
    when(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated Title',
        content: 'Updated body',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 's1',
      noteId: 'n1',
      title: '  Updated Title  ',
      content: 'Updated body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated Title',
        content: 'Updated body',
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when title is invalid or content too long',
    () async {
      await expectLater(
        () =>
            useCase(subjectId: 's1', noteId: 'n1', title: '', content: 'Body'),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => useCase(
          subjectId: 's1',
          noteId: 'n1',
          title: 'Valid',
          content: 'A' * 20001,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    },
  );

  test('propagates Failure from repository', () async {
    when(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Valid',
        content: 'Body',
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Valid',
        content: 'Body',
      ),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
