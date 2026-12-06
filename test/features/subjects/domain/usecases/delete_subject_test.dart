import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late DeleteSubject useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = DeleteSubject(repository);
  });

  test('delegates deleteSubject to repository', () async {
    when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});

    await useCase('s1');

    verify(() => repository.deleteSubject('s1')).called(1);
  });

  test('propagates Failure when deleteSubject throws', () async {
    when(() => repository.deleteSubject('s1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase('s1'), throwsA(isA<NetworkFailure>()));
  });
}
