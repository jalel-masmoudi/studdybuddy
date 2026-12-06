import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

class _MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late _MockSendPasswordReset sendPasswordReset;

  setUp(() {
    sendPasswordReset = _MockSendPasswordReset();
  });

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, success] when SendPasswordReset succeeds',
    build: () {
      when(() => sendPasswordReset(email: 'student@uni.edu'))
          .thenAnswer((_) async {});
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendResetLink(email: 'student@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.success,
        successMessage: 'If an account exists, a reset email was sent',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when SendPasswordReset throws NetworkFailure',
    build: () {
      when(() => sendPasswordReset(email: 'student@uni.edu'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendResetLink(email: 'student@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
