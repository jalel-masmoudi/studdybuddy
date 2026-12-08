import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/get_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

class _MockWatchNotes extends Mock implements WatchNotes {}

class _MockGetSubject extends Mock implements GetSubject {}

class _MockRenameSubject extends Mock implements RenameSubject {}

class _MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late _MockWatchNotes watchNotes;
  late _MockGetSubject getSubject;
  late _MockRenameSubject renameSubject;
  late _MockDeleteSubject deleteSubject;

  setUp(() {
    watchNotes = _MockWatchNotes();
    getSubject = _MockGetSubject();
    renameSubject = _MockRenameSubject();
    deleteSubject = _MockDeleteSubject();
  });

  const subject = Subject(id: 's1', name: 'Networks', colorValue: 0xFF3B5BF5);
  const note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Layers',
    content: 'Physical to Application',
  );

  NotesCubit buildCubit() =>
      NotesCubit(watchNotes, getSubject, renameSubject, deleteSubject);

  blocTest<NotesCubit, NotesState>(
    'load emits [loading, success] with subject and notes',
    build: () {
      when(() => getSubject('s1')).thenAnswer((_) async => subject);
      when(() => watchNotes('s1')).thenAnswer((_) => Stream.value([note]));
      return buildCubit();
    },
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.success, subject: subject, notes: [note]),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'load emits [loading, failure] when notes stream emits Failure',
    build: () {
      when(() => getSubject('s1')).thenAnswer((_) async => subject);
      when(() => watchNotes('s1')).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(
        status: NotesStatus.failure,
        subject: subject,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'load emits [loading, failure] when subject is missing',
    build: () {
      when(() => getSubject('s1'))
          .thenThrow(const NotFoundFailure('Subject not found'));
      return buildCubit();
    },
    act: (cubit) => cubit.load('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(
        status: NotesStatus.failure,
        errorMessage: 'Subject not found',
      ),
    ],
    verify: (_) => verifyNever(() => watchNotes(any())),
  );

  blocTest<NotesCubit, NotesState>(
    'renameSubject updates subject name on success',
    build: () {
      when(() => renameSubject(subjectId: 's1', name: '  Computer Networks  '))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NotesState(status: NotesStatus.success, subject: subject),
    act: (cubit) => cubit.renameSubject('s1', '  Computer Networks  '),
    expect: () => const [
      NotesState(
        status: NotesStatus.success,
        subject: Subject(
          id: 's1',
          name: 'Computer Networks',
          colorValue: 0xFF3B5BF5,
        ),
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'renameSubject clears stale error and emits actionErrorMessage on failure',
    build: () {
      when(() => renameSubject(subjectId: 's1', name: ''))
          .thenThrow(const ValidationFailure('Subject name is required'));
      return buildCubit();
    },
    seed: () => const NotesState(
      status: NotesStatus.success,
      subject: subject,
      actionErrorMessage: 'Subject name is required',
    ),
    act: (cubit) => cubit.renameSubject('s1', ''),
    expect: () => const [
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        actionErrorMessage: null,
      ),
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        actionErrorMessage: 'Subject name is required',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'deleteSubject emits subjectDeleted on success',
    build: () {
      when(() => deleteSubject('s1')).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NotesState(status: NotesStatus.success, subject: subject),
    act: (cubit) => cubit.deleteSubject('s1'),
    expect: () => const [
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        subjectDeleted: true,
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'deleteSubject clears stale error and emits actionErrorMessage on failure',
    build: () {
      when(() => deleteSubject('s1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () => const NotesState(
      status: NotesStatus.success,
      subject: subject,
      actionErrorMessage: 'No connection. Try again.',
    ),
    act: (cubit) => cubit.deleteSubject('s1'),
    expect: () => const [
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        actionErrorMessage: null,
      ),
      NotesState(
        status: NotesStatus.success,
        subject: subject,
        actionErrorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
