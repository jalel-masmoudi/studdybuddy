import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class _MockWatchSubjects extends Mock implements WatchSubjects {}

class _MockCreateSubject extends Mock implements CreateSubject {}

class _MockRenameSubject extends Mock implements RenameSubject {}

class _MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class _MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late _MockWatchSubjects watchSubjects;
  late _MockCreateSubject createSubject;
  late _MockRenameSubject renameSubject;
  late _MockCountSubjectNotes countSubjectNotes;
  late _MockDeleteSubject deleteSubject;

  setUp(() {
    watchSubjects = _MockWatchSubjects();
    createSubject = _MockCreateSubject();
    renameSubject = _MockRenameSubject();
    countSubjectNotes = _MockCountSubjectNotes();
    deleteSubject = _MockDeleteSubject();
  });

  const subject = Subject(id: 's1', name: 'Algebra', colorValue: 0xFF3B5BF5);

  SubjectsCubit buildCubit() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    countSubjectNotes,
    deleteSubject,
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'watch emits [loading, success] when stream emits subjects',
    build: () {
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
      return buildCubit();
    },
    act: (cubit) => cubit.watch(),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'watch emits [loading, failure] when stream emits Failure',
    build: () {
      when(() => watchSubjects()).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.watch(),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'createSubject emits mutating states and clears mutating on success',
    build: () {
      when(() => createSubject(name: 'Algebra', colorValue: 0xFF3B5BF5))
          .thenAnswer((_) async => subject);
      return buildCubit();
    },
    seed: () => const SubjectsState(status: SubjectsStatus.success),
    act: (cubit) =>
        cubit.createSubject(name: 'Algebra', colorValue: 0xFF3B5BF5),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.success, isMutating: true),
      SubjectsState(status: SubjectsStatus.success, isMutating: false),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'createSubject emits actionErrorMessage when CreateSubject throws',
    build: () {
      when(() => createSubject(name: '', colorValue: 0xFF3B5BF5))
          .thenThrow(const ValidationFailure('Subject name is required'));
      return buildCubit();
    },
    seed: () => const SubjectsState(status: SubjectsStatus.success),
    act: (cubit) => cubit.createSubject(name: '', colorValue: 0xFF3B5BF5),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.success, isMutating: true),
      SubjectsState(
        status: SubjectsStatus.success,
        isMutating: false,
        actionErrorMessage: 'Subject name is required',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'deleteSubject emits actionErrorMessage on failure',
    build: () {
      when(() => deleteSubject('s1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () => const SubjectsState(
      status: SubjectsStatus.success,
      subjects: [subject],
    ),
    act: (cubit) => cubit.deleteSubject('s1'),
    expect: () => const [
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [subject],
        isMutating: true,
      ),
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [subject],
        isMutating: false,
        actionErrorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
