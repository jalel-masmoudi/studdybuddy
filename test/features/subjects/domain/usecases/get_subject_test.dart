import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/get_subject.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late GetSubject useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = GetSubject(repository);
  });

  const subject = Subject(id: 's1', name: 'Algebra', colorValue: 0xFF3B5BF5);

  test('returns Subject from repository', () async {
    when(() => repository.getSubject('s1')).thenAnswer((_) async => subject);

    final result = await useCase('s1');

    expect(result, subject);
  });

  test('propagates NotFoundFailure when repository throws', () async {
    when(() => repository.getSubject('s1'))
        .thenThrow(const NotFoundFailure('Subject not found'));

    await expectLater(() => useCase('s1'), throwsA(isA<NotFoundFailure>()));
  });
}
