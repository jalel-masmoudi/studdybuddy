import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = Register(repository);
  });

  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Alice');

  test(
    'trims name, normalizes email, and returns AppUser on success',
    () async {
      when(
        () => repository.register(
          displayName: 'Alice',
          email: 'a@b.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => user);

      final result = await useCase(
        displayName: '  Alice  ',
        email: ' A@B.COM ',
        password: 'password123',
        confirmPassword: 'password123',
      );

      expect(result, user);
      verify(
        () => repository.register(
          displayName: 'Alice',
          email: 'a@b.com',
          password: 'password123',
        ),
      ).called(1);
    },
  );

  test('throws ValidationFailure when confirmPassword mismatches', () async {
    await expectLater(
      () => useCase(
        displayName: 'Alice',
        email: 'a@b.com',
        password: 'password123',
        confirmPassword: 'otherpassword',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('propagates Failure from repository', () async {
    when(
      () => repository.register(
        displayName: 'Alice',
        email: 'a@b.com',
        password: 'password123',
      ),
    ).thenThrow(const AuthFailure('This email is already used'));

    await expectLater(
      () => useCase(
        displayName: 'Alice',
        email: 'a@b.com',
        password: 'password123',
        confirmPassword: 'password123',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });
}
