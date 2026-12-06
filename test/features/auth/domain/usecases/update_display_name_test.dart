import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late UpdateDisplayName useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  const updated = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Jalel');

  test('trims name and returns updated AppUser on success', () async {
    when(() => repository.updateDisplayName(displayName: 'Jalel'))
        .thenAnswer((_) async => updated);

    final result = await useCase(displayName: '  Jalel  ');

    expect(result, updated);
    verify(() => repository.updateDisplayName(displayName: 'Jalel')).called(1);
  });

  test('throws ValidationFailure when name is invalid', () async {
    await expectLater(
      () => useCase(displayName: 'A'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('rethrows Failure when repository fails', () async {
    when(() => repository.updateDisplayName(displayName: 'Jalel'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(displayName: 'Jalel'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
