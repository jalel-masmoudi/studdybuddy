import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

class _MockRegister extends Mock implements Register {}

void main() {
  late _MockRegister registerUseCase;

  setUp(() {
    registerUseCase = _MockRegister();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara',
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when Register succeeds',
    build: () {
      when(
        () => registerUseCase(
          displayName: 'Sara',
          email: 'student@uni.edu',
          password: 'password123',
          confirmPassword: 'password123',
        ),
      ).thenAnswer((_) async => user);
      return RegisterCubit(registerUseCase);
    },
    act: (cubit) => cubit.register(
      displayName: 'Sara',
      email: 'student@uni.edu',
      password: 'password123',
      confirmPassword: 'password123',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when Register throws AuthFailure',
    build: () {
      when(
        () => registerUseCase(
          displayName: 'Sara',
          email: 'student@uni.edu',
          password: 'password123',
          confirmPassword: 'password123',
        ),
      ).thenThrow(const AuthFailure('This email is already used'));
      return RegisterCubit(registerUseCase);
    },
    act: (cubit) => cubit.register(
      displayName: 'Sara',
      email: 'student@uni.edu',
      password: 'password123',
      confirmPassword: 'password123',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );
}
