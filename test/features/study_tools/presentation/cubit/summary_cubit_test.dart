import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

class _MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late _MockSummarizeNote summarizeNote;

  setUp(() {
    summarizeNote = _MockSummarizeNote();
  });

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Model',
    content: 'A' * 220,
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, success] when SummarizeNote succeeds',
    build: () {
      when(() => summarizeNote(note))
          .thenAnswer((_) async => '- Point 1\n- Point 2\n- Point 3');
      return SummaryCubit(summarizeNote);
    },
    seed: () => SummaryState(note: note),
    act: (cubit) => cubit.generate(),
    expect: () => [
      SummaryState(status: SummaryStatus.loading, note: note),
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.success)
          .having(
            (s) => s.note?.summary,
            'summary',
            '- Point 1\n- Point 2\n- Point 3',
          ),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, failure] when SummarizeNote throws AiFailure',
    build: () {
      when(() => summarizeNote(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return SummaryCubit(summarizeNote);
    },
    seed: () => SummaryState(note: note),
    act: (cubit) => cubit.generate(),
    expect: () => [
      SummaryState(status: SummaryStatus.loading, note: note),
      SummaryState(
        status: SummaryStatus.failure,
        note: note,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  final futureNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Clock Skew',
    content: 'B' * 220,
    updatedAt: DateTime.now().add(const Duration(minutes: 5)),
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate clears outdated state even when note updatedAt is ahead of device clock',
    build: () {
      when(() => summarizeNote(futureNote))
          .thenAnswer((_) async => '- Fresh point');
      return SummaryCubit(summarizeNote);
    },
    seed: () => SummaryState(note: futureNote),
    act: (cubit) => cubit.generate(),
    expect: () => [
      SummaryState(status: SummaryStatus.loading, note: futureNote),
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.success)
          .having((s) => s.isSummaryOutdated, 'isSummaryOutdated', isFalse),
    ],
  );
}
