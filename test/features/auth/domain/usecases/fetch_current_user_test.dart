import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late FetchCurrentUser useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = FetchCurrentUser(repository);
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara',
  );

  test('returns AppUser from repository on success', () async {
    when(() => repository.fetchCurrentUser()).thenAnswer((_) async => user);

    final result = await useCase();

    expect(result, user);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.fetchCurrentUser())
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase(), throwsA(isA<NetworkFailure>()));
  });
}
