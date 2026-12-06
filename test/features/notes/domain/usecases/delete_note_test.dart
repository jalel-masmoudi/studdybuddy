import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repository;
  late DeleteNote useCase;

  setUp(() {
    repository = _MockNotesRepository();
    useCase = DeleteNote(repository);
  });

  test('delegates deleteNote to repository', () async {
    when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async {});

    await useCase(subjectId: 's1', noteId: 'n1');

    verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .called(1);
  });

  test('propagates Failure when deleteNote fails', () async {
    when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
