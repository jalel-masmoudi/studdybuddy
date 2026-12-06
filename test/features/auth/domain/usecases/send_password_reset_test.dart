import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('normalizes email and delegates to repository on success', () async {
    when(() => repository.sendPasswordReset(email: 'a@b.com'))
        .thenAnswer((_) async {});

    await useCase(email: '  A@B.COM ');

    verify(() => repository.sendPasswordReset(email: 'a@b.com')).called(1);
  });

  test('throws ValidationFailure when email is invalid', () async {
    await expectLater(
      () => useCase(email: 'invalid'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('rethrows Failure when repository fails', () async {
    when(() => repository.sendPasswordReset(email: 'a@b.com'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(email: 'a@b.com'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
