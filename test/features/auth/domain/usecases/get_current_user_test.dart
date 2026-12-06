import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late GetCurrentUser useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = GetCurrentUser(repository);
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara',
  );

  test('returns current user from repository', () {
    when(() => repository.currentUser).thenReturn(user);

    expect(useCase(), user);
  });

  test('propagates Failure if repository throws', () {
    when(() => repository.currentUser)
        .thenThrow(const AuthFailure('Not signed in'));

    expect(() => useCase(), throwsA(isA<AuthFailure>()));
  });
}
