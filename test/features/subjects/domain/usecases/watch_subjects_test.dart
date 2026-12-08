import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late WatchSubjects useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = WatchSubjects(repository);
  });

  const subjects = [Subject(id: 's1', name: 'Algebra', colorValue: 0xFF3B5BF5)];

  test('emits subjects list from repository', () async {
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value(subjects));

    await expectLater(useCase(), emits(subjects));
  });

  test('emits error when repository stream fails', () async {
    when(() => repository.watchSubjects()).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    await expectLater(useCase(), emitsError(isA<NetworkFailure>()));
  });
}
