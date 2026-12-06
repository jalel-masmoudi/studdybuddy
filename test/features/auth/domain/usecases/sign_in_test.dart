import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Alice');

  test('normalizes email and returns AppUser on success', () async {
    when(() => repository.signIn(email: 'a@b.com', password: 'password123'))
        .thenAnswer((_) async => user);

    final result = await useCase(email: '  A@B.COM ', password: 'password123');

    expect(result, user);
    verify(() => repository.signIn(email: 'a@b.com', password: 'password123'))
        .called(1);
  });

  test(
    'throws ValidationFailure without calling repository when invalid',
    () async {
      await expectLater(
        () => useCase(email: 'bad-email', password: 'password123'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    },
  );

  test('rethrows AuthFailure when repository fails', () async {
    when(() => repository.signIn(email: 'a@b.com', password: 'password123'))
        .thenThrow(const AuthFailure('Wrong email or password'));

    await expectLater(
      () => useCase(email: 'a@b.com', password: 'password123'),
      throwsA(isA<AuthFailure>()),
    );
  });
}
