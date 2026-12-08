import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

class _MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late _MockSubjectsCubit subjectsCubit;

  setUp(() async {
    await sl.reset();
    subjectsCubit = _MockSubjectsCubit();
    when(() => subjectsCubit.watch()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() =>
      MaterialApp(theme: AppTheme.lightTheme, home: const SubjectsPage());

  testWidgets('renders progress indicator when loading', (tester) async {
    when(() => subjectsCubit.state)
        .thenReturn(const SubjectsState(status: SubjectsStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error message and retry button on failure', (
    tester,
  ) async {
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(() => subjectsCubit.watch()).called(2);
  });

  testWidgets('renders empty state with Create your first subject button', (
    tester,
  ) async {
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success, subjects: []),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Create your first subject'), findsOneWidget);
  });

  testWidgets('renders subjects list with color and name', (tester) async {
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(
        status: SubjectsStatus.success,
        subjects: [Subject(id: 's1', name: 'Networks', colorValue: 0xFF3B5BF5)],
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Networks'), findsOneWidget);
    final accentFinder = find.byWidgetPredicate((widget) {
      if (widget is Container && widget.decoration is BoxDecoration) {
        final decoration = widget.decoration! as BoxDecoration;
        return decoration.color == const Color(0xFF3B5BF5);
      }
      return false;
    });
    expect(accentFinder, findsOneWidget);
  });
}
