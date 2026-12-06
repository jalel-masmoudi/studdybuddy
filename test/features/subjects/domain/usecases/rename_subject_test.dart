import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late RenameSubject useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = RenameSubject(repository);
  });

  test('trims name and calls repository.renameSubject', () async {
    when(
      () => repository.renameSubject(subjectId: 's1', name: 'Linear Algebra'),
    ).thenAnswer((_) async {});

    await useCase(subjectId: 's1', name: '  Linear Algebra ');

    verify(
      () => repository.renameSubject(subjectId: 's1', name: 'Linear Algebra'),
    ).called(1);
  });

  test('throws ValidationFailure when new name is invalid', () async {
    await expectLater(
      () => useCase(subjectId: 's1', name: ''),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('propagates Failure from repository', () async {
    when(() => repository.renameSubject(subjectId: 's1', name: 'Algebra'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 's1', name: 'Algebra'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
