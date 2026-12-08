import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_page.dart';

class _MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  late _MockNoteEditorCubit editorCubit;

  setUp(() async {
    await sl.reset();
    editorCubit = _MockNoteEditorCubit();
    when(() => editorCubit.initNew()).thenReturn(null);
    when(() => editorCubit.loadNote(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async {});
    sl.registerFactory<NoteEditorCubit>(() => editorCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildNewNote() => MaterialApp(
    theme: AppTheme.lightTheme,
    home: const NoteEditorPage(subjectId: 's1'),
  );

  Widget buildEditNote() => MaterialApp(
    theme: AppTheme.lightTheme,
    home: const NoteEditorPage(subjectId: 's1', noteId: 'n1'),
  );

  testWidgets('renders loading indicator when loading existing note', (
    tester,
  ) async {
    when(() => editorCubit.state)
        .thenReturn(const NoteEditorState(status: NoteEditorStatus.loading));

    await tester.pumpWidget(buildEditNote());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state with retry button on load failure', (
    tester,
  ) async {
    when(() => editorCubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.pumpWidget(buildEditNote());

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => editorCubit.loadNote(subjectId: 's1', noteId: 'n1')).called(2);
  });

  testWidgets('renders live character counter and Save button in new mode', (
    tester,
  ) async {
    when(() => editorCubit.state)
        .thenReturn(const NoteEditorState(status: NoteEditorStatus.ready));

    await tester.pumpWidget(buildNewNote());

    expect(find.text('0 / 20000'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Hello');
    await tester.pump();
    expect(find.text('5 / 20000'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
  });

  testWidgets('renders Study and Delete controls when editing existing note', (
    tester,
  ) async {
    when(() => editorCubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.ready,
        note: Note(
          id: 'n1',
          subjectId: 's1',
          title: 'TCP/IP',
          content: 'Packets',
        ),
      ),
    );

    await tester.pumpWidget(buildEditNote());

    expect(find.text('Study'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.text('TCP/IP'), findsOneWidget);
    expect(find.text('Packets'), findsOneWidget);
  });
}
