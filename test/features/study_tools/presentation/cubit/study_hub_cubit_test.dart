import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';

class _MockGetNote extends Mock implements GetNote {}

void main() {
  late _MockGetNote getNote;

  setUp(() {
    getNote = _MockGetNote();
  });

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'OSI Model',
    content: 'A' * 220,
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'load emits [loading, success] when GetNote returns note',
    build: () {
      when(() => getNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async => note);
      return StudyHubCubit(getNote);
    },
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const StudyHubState(status: StudyHubStatus.loading),
      StudyHubState(status: StudyHubStatus.success, note: note),
    ],
  );

  blocTest<StudyHubCubit, StudyHubState>(
    'load emits [loading, failure] when GetNote throws Failure',
    build: () {
      when(() => getNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      return StudyHubCubit(getNote);
    },
    act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
    expect: () => const [
      StudyHubState(status: StudyHubStatus.loading),
      StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'This note was deleted',
      ),
    ],
  );
}
