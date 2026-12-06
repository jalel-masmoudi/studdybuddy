import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_page.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

class _MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

void main() {
  late _MockNotesCubit notesCubit;

  setUp(() async {
    await sl.reset();
    notesCubit = _MockNotesCubit();
    when(() => notesCubit.load('s1')).thenAnswer((_) async {});
    sl.registerFactory<NotesCubit>(() => notesCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() => MaterialApp(
    theme: AppTheme.lightTheme,
    home: const SubjectNotesPage(subjectId: 's1'),
  );

  testWidgets('renders loading indicator when loading', (tester) async {
    when(() => notesCubit.state)
        .thenReturn(const NotesState(status: NotesStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state with retry button on failure', (
    tester,
  ) async {
    when(() => notesCubit.state).thenReturn(
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => notesCubit.load('s1')).called(2);
  });

  testWidgets('renders empty state with New note button', (tester) async {
    when(() => notesCubit.state).thenReturn(
      const NotesState(
        status: NotesStatus.success,
        subject: Subject(id: 's1', name: 'Networks', colorValue: 0xFF3B5BF5),
        notes: [],
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('New note'), findsWidgets);
  });

  testWidgets('renders note title and content preview in list', (tester) async {
    when(() => notesCubit.state).thenReturn(
      NotesState(
        status: NotesStatus.success,
        subject: const Subject(
          id: 's1',
          name: 'Networks',
          colorValue: 0xFF3B5BF5,
        ),
        notes: [
          Note(
            id: 'n1',
            subjectId: 's1',
            title: 'OSI Model',
            content: 'Seven layers of networking',
            updatedAt: DateTime(2026, 12, 1),
          ),
        ],
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Networks'), findsOneWidget);
    expect(find.text('OSI Model'), findsOneWidget);
    expect(find.text('Seven layers of networking'), findsOneWidget);
  });
}
