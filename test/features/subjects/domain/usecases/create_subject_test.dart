import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/constants/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';

class _MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late _MockSubjectsRepository repository;
  late CreateSubject useCase;

  setUp(() {
    repository = _MockSubjectsRepository();
    useCase = CreateSubject(repository);
  });

  final color = SubjectPalette.colors.first;
  final created = Subject(id: 's1', name: 'Networks', colorValue: color);

  test('trims name and delegates creation to repository', () async {
    when(() => repository.createSubject(name: 'Networks', colorValue: color))
        .thenAnswer((_) async => created);

    final result = await useCase(name: '  Networks  ', colorValue: color);

    expect(result, created);
    verify(() => repository.createSubject(name: 'Networks', colorValue: color))
        .called(1);
  });

  test(
    'throws ValidationFailure when name is empty or color invalid',
    () async {
      await expectLater(
        () => useCase(name: '   ', colorValue: color),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => useCase(name: 'Networks', colorValue: 0xFF123456),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      );
    },
  );

  test('propagates Failure when repository fails', () async {
    when(() => repository.createSubject(name: 'Networks', colorValue: color))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(name: 'Networks', colorValue: color),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
