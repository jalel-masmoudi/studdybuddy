import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repository;
  late WatchNotes useCase;

  setUp(() {
    repository = _MockNotesRepository();
    useCase = WatchNotes(repository);
  });

  const notes = [
    Note(
      id: 'n1',
      subjectId: 's1',
      title: 'OSI Model',
      content: 'Seven layers...',
    ),
  ];

  test('emits notes stream from repository', () async {
    when(() => repository.watchNotes('s1'))
        .thenAnswer((_) => Stream.value(notes));

    await expectLater(useCase('s1'), emits(notes));
  });

  test('emits error when repository stream fails', () async {
    when(() => repository.watchNotes('s1')).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    await expectLater(useCase('s1'), emitsError(isA<NetworkFailure>()));
  });
}
