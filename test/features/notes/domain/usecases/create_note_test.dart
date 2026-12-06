import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repository;
  late CreateNote useCase;

  setUp(() {
    repository = _MockNotesRepository();
    useCase = CreateNote(repository);
  });

  const created = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP Handshake',
    content: 'SYN, SYN-ACK, ACK',
  );

  test('trims title and creates note via repository', () async {
    when(
      () => repository.createNote(
        subjectId: 's1',
        title: 'TCP Handshake',
        content: 'SYN, SYN-ACK, ACK',
      ),
    ).thenAnswer((_) async => created);

    final result = await useCase(
      subjectId: 's1',
      title: '  TCP Handshake  ',
      content: 'SYN, SYN-ACK, ACK',
    );

    expect(result, created);
  });

  test('throws ValidationFailure when title is empty', () async {
    await expectLater(
      () => useCase(subjectId: 's1', title: '   ', content: 'Body'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });

  test('propagates Failure when repository fails', () async {
    when(
      () => repository.createNote(
        subjectId: 's1',
        title: 'TCP Handshake',
        content: 'Body',
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 's1', title: 'TCP Handshake', content: 'Body'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
