import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

class _MockSignIn extends Mock implements SignIn {}

void main() {
  late _MockSignIn signIn;

  setUp(() {
    signIn = _MockSignIn();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara',
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when SignIn succeeds',
    build: () {
      when(() => signIn(email: 'student@uni.edu', password: 'password123'))
          .thenAnswer((_) async => user);
      return LoginCubit(signIn);
    },
    act: (cubit) =>
        cubit.signIn(email: 'student@uni.edu', password: 'password123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
    verify: (_) {
      verify(() => signIn(email: 'student@uni.edu', password: 'password123'))
          .called(1);
    },
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] when SignIn throws AuthFailure',
    build: () {
      when(() => signIn(email: 'student@uni.edu', password: 'wrong'))
          .thenThrow(const AuthFailure('Wrong email or password'));
      return LoginCubit(signIn);
    },
    act: (cubit) => cubit.signIn(email: 'student@uni.edu', password: 'wrong'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );
}
