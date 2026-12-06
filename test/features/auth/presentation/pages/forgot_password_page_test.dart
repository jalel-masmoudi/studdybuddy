import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';

class _MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

void main() {
  late _MockForgotPasswordCubit forgotPasswordCubit;

  setUp(() async {
    await sl.reset();
    forgotPasswordCubit = _MockForgotPasswordCubit();
    sl.registerFactory<ForgotPasswordCubit>(() => forgotPasswordCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() =>
      MaterialApp(theme: AppTheme.lightTheme, home: const ForgotPasswordPage());

  testWidgets('renders progress indicator when loading', (tester) async {
    when(() => forgotPasswordCubit.state).thenReturn(
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows generic confirmation message when reset succeeds', (
    tester,
  ) async {
    when(() => forgotPasswordCubit.state).thenReturn(
      const ForgotPasswordState(
        status: ForgotPasswordStatus.success,
        successMessage: 'If an account exists, a reset email was sent',
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });

  testWidgets('shows error snackbar when reset fails', (tester) async {
    when(() => forgotPasswordCubit.state)
        .thenReturn(const ForgotPasswordState());
    whenListen(
      forgotPasswordCubit,
      Stream<ForgotPasswordState>.fromIterable([
        const ForgotPasswordState(status: ForgotPasswordStatus.loading),
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ]),
      initialState: const ForgotPasswordState(),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
  });
}
