import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late CountSubjectNotes useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = CountSubjectNotes(repository);
  });

  test('returns note count from repository', () async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 4);

    final count = await useCase('s1');

    expect(count, 4);
  });

  test('propagates Failure when countNotes throws', () async {
    when(() => repository.countNotes('s1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase('s1'), throwsA(isA<NetworkFailure>()));
  });
}
