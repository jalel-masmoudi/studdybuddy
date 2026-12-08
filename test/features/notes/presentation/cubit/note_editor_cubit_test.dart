import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

class _MockGetNote extends Mock implements GetNote {}

class _MockCreateNote extends Mock implements CreateNote {}

class _MockUpdateNote extends Mock implements UpdateNote {}

class _MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late _MockGetNote getNote;
  late _MockCreateNote createNote;
  late _MockUpdateNote updateNote;
  late _MockDeleteNote deleteNote;

  setUp(() {
    getNote = _MockGetNote();
    createNote = _MockCreateNote();
    updateNote = _MockUpdateNote();
    deleteNote = _MockDeleteNote();
  });

  const note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP/IP',
    content: 'Packets and routing',
  );

  NoteEditorCubit buildCubit() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  blocTest<NoteEditorCubit, NoteEditorState>(
    'loadNote emits [loading, ready] when GetNote succeeds',
    build: () {
      when(() => getNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async => note);
      return buildCubit();
    },
    act: (cubit) => cubit.loadNote(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(status: NoteEditorStatus.ready, note: note),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'loadNote emits [loading, notFound] when GetNote throws NotFoundFailure',
    build: () {
      when(() => getNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      return buildCubit();
    },
    act: (cubit) => cubit.loadNote(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(
        status: NoteEditorStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote creates note and emits [saving, saved] when noteId is null',
    build: () {
      when(
        () => createNote(
          subjectId: 's1',
          title: 'TCP/IP',
          content: 'Packets and routing',
        ),
      ).thenAnswer((_) async => note);
      return buildCubit();
    },
    seed: () => const NoteEditorState(status: NoteEditorStatus.ready),
    act: (cubit) => cubit.saveNote(
      subjectId: 's1',
      title: 'TCP/IP',
      content: 'Packets and routing',
    ),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(status: NoteEditorStatus.saved, note: note),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote emits [saving, ready with error] when validation fails',
    build: () {
      when(() => createNote(subjectId: 's1', title: '', content: 'Body'))
          .thenThrow(const ValidationFailure('Title is required'));
      return buildCubit();
    },
    seed: () => const NoteEditorState(status: NoteEditorStatus.ready),
    act: (cubit) => cubit.saveNote(subjectId: 's1', title: '', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.ready,
        actionErrorMessage: 'Title is required',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote emits [saving, ready with error] when repository fails',
    build: () {
      when(
        () => updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'TCP/IP',
          content: 'Body',
        ),
      ).thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.saveNote(
      subjectId: 's1',
      noteId: 'n1',
      title: 'TCP/IP',
      content: 'Body',
    ),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(
        status: NoteEditorStatus.ready,
        note: note,
        actionErrorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'loadNote emits [loading, failure] when GetNote throws NetworkFailure',
    build: () {
      when(() => getNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    act: (cubit) => cubit.loadNote(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote updates note and emits [saving, saved] when noteId is present',
    build: () {
      when(
        () => updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'TCP/IP v2',
          content: 'Updated body',
        ),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.saveNote(
      subjectId: 's1',
      noteId: 'n1',
      title: 'TCP/IP v2',
      content: 'Updated body',
    ),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(status: NoteEditorStatus.saved, note: note),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'deleteNote emits [saving, deleted] on success',
    build: () {
      when(() => deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.deleteNote(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(status: NoteEditorStatus.deleted, note: note),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'deleteNote emits [saving, ready with error] when DeleteNote fails',
    build: () {
      when(() => deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.deleteNote(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(
        status: NoteEditorStatus.ready,
        note: note,
        actionErrorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
