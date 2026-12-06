import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late WatchAuthState useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = WatchAuthState(repository);
  });

  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Alice');

  test('forwards authStateChanges stream from repository', () async {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream<AppUser?>.fromIterable([null, user]));

    await expectLater(useCase(), emitsInOrder([null, user]));
  });

  test('forwards errors emitted by repository stream', () async {
    when(() => repository.authStateChanges()).thenAnswer(
      (_) => Stream<AppUser?>.error(
        const NetworkFailure('No connection. Try again.'),
      ),
    );

    await expectLater(useCase(), emitsError(isA<NetworkFailure>()));
  });
}
