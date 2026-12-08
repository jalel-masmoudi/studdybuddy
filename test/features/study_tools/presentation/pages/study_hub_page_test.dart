import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';

class _MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class _MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class _MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class _MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  late _MockStudyHubCubit hubCubit;
  late _MockSummaryCubit summaryCubit;
  late _MockQuizCubit quizCubit;
  late _MockFlashcardsCubit flashcardsCubit;

  setUpAll(() {
    registerFallbackValue(
      const Note(id: 'fallback', subjectId: 's1', title: 'T', content: ''),
    );
  });

  setUp(() async {
    await sl.reset();
    hubCubit = _MockStudyHubCubit();
    summaryCubit = _MockSummaryCubit();
    quizCubit = _MockQuizCubit();
    flashcardsCubit = _MockFlashcardsCubit();

    when(() => hubCubit.load(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async {});
    when(() => summaryCubit.seedNote(any())).thenReturn(null);

    sl.registerFactory<StudyHubCubit>(() => hubCubit);
    sl.registerFactory<SummaryCubit>(() => summaryCubit);
    sl.registerFactory<QuizCubit>(() => quizCubit);
    sl.registerFactory<FlashcardsCubit>(() => flashcardsCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() => MaterialApp(
    theme: AppTheme.lightTheme,
    home: const StudyHubPage(subjectId: 's1', noteId: 'n1'),
  );

  testWidgets('renders loading indicator when loading note', (tester) async {
    when(() => hubCubit.state)
        .thenReturn(const StudyHubState(status: StudyHubStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state with Retry button on failure', (
    tester,
  ) async {
    when(() => hubCubit.state).thenReturn(
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => hubCubit.load(subjectId: 's1', noteId: 'n1')).called(2);
  });

  testWidgets('Summary tab shows disabled hint for short note', (tester) async {
    const shortNote = Note(
      id: 'n1',
      subjectId: 's1',
      title: 'Quick Note',
      content: 'Too short',
    );
    when(() => hubCubit.state).thenReturn(
      const StudyHubState(status: StudyHubStatus.success, note: shortNote),
    );
    when(() => summaryCubit.state)
        .thenReturn(const SummaryState(note: shortNote));
    when(() => quizCubit.state).thenReturn(const QuizState());
    when(() => flashcardsCubit.state).thenReturn(const FlashcardsState());

    await tester.pumpWidget(buildSubject());

    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Flashcards'), findsOneWidget);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('Summary tab shows saved summary and outdated banner', (
    tester,
  ) async {
    final outdatedNote = Note(
      id: 'n1',
      subjectId: 's1',
      title: 'OSI Model',
      content: 'A' * 220,
      summary: '- Layer 1 is physical\n- Layer 7 is application',
      summaryUpdatedAt: DateTime(2026, 12, 1, 10),
      updatedAt: DateTime(2026, 12, 2, 10),
    );
    when(() => hubCubit.state).thenReturn(
      StudyHubState(status: StudyHubStatus.success, note: outdatedNote),
    );
    when(() => summaryCubit.state).thenReturn(
      SummaryState(status: SummaryStatus.success, note: outdatedNote),
    );
    when(() => quizCubit.state).thenReturn(const QuizState());
    when(() => flashcardsCubit.state).thenReturn(const FlashcardsState());

    await tester.pumpWidget(buildSubject());

    expect(find.text('Your note changed since this summary'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
  });

  testWidgets(
    'Quiz and Flashcards tabs render interactive results and errors',
    (tester) async {
      final note = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'OSI Model',
        content: 'A' * 220,
      );
      when(
        () => hubCubit.state,
      ).thenReturn(StudyHubState(status: StudyHubStatus.success, note: note));
      when(() => summaryCubit.state).thenReturn(SummaryState(note: note));
      when(() => quizCubit.state).thenReturn(
        const QuizState(
          status: QuizStatus.completed,
          questions: [
            QuizQuestion(
              question: 'Q1?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 0,
              explanation: 'Because A.',
            ),
          ],
          score: 1,
        ),
      );
      when(() => flashcardsCubit.state).thenReturn(
        const FlashcardsState(
          status: FlashcardsStatus.success,
          cards: [
            Flashcard(front: 'Front 1', back: 'Back 1'),
            Flashcard(front: 'Front 2', back: 'Back 2'),
          ],
          currentIndex: 0,
        ),
      );

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Retry same quiz'), findsOneWidget);
      expect(find.text('New quiz'), findsOneWidget);

      await tester.tap(find.text('Flashcards'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Front 1'), findsOneWidget);
    },
  );

  testWidgets(
    'Quiz and Flashcards tabs render AI error states and retry controls',
    (tester) async {
      final note = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'OSI Model',
        content: 'A' * 220,
      );
      when(
        () => hubCubit.state,
      ).thenReturn(StudyHubState(status: StudyHubStatus.success, note: note));
      when(() => summaryCubit.state).thenReturn(SummaryState(note: note));
      when(() => quizCubit.state).thenReturn(
        const QuizState(
          status: QuizStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
      when(() => flashcardsCubit.state).thenReturn(
        const FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(
        find.text("AI couldn't generate this. Try again."),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Flashcards'));
      await tester.pumpAndSettle();
      expect(
        find.text("AI couldn't generate this. Try again."),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'Summary tab shows short-note hint and disables Regenerate when shortened',
    (tester) async {
      const shortenedNote = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'Shortened Note',
        content: 'Short body',
        summary: '- Saved bullet',
      );
      when(() => hubCubit.state).thenReturn(
        const StudyHubState(
          status: StudyHubStatus.success,
          note: shortenedNote,
        ),
      );
      when(() => summaryCubit.state).thenReturn(
        const SummaryState(status: SummaryStatus.success, note: shortenedNote),
      );
      when(() => quizCubit.state).thenReturn(const QuizState());
      when(() => flashcardsCubit.state).thenReturn(const FlashcardsState());

      await tester.pumpWidget(buildSubject());

      expect(
        find.text('Write at least 200 characters to use AI tools'),
        findsOneWidget,
      );
      final regenerateBtn = tester.widget<OutlinedButton>(
        find.byType(OutlinedButton),
      );
      expect(regenerateBtn.onPressed, isNull);
    },
  );
}
