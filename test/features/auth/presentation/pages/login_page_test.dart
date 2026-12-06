import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';

class _MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late _MockLoginCubit loginCubit;

  setUp(() async {
    await sl.reset();
    loginCubit = _MockLoginCubit();
    sl.registerFactory<LoginCubit>(() => loginCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() =>
      MaterialApp(theme: AppTheme.lightTheme, home: const LoginPage());

  testWidgets('renders progress indicator and disables button when loading', (
    tester,
  ) async {
    when(() => loginCubit.state)
        .thenReturn(const LoginState(status: LoginStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows error snackbar when failure state is emitted', (
    tester,
  ) async {
    when(() => loginCubit.state).thenReturn(const LoginState());
    whenListen(
      loginCubit,
      Stream<LoginState>.fromIterable([
        const LoginState(status: LoginStatus.loading),
        const LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ]),
      initialState: const LoginState(),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pump();

    expect(find.text('Wrong email or password'), findsOneWidget);
  });

  testWidgets(
    'validates fields locally without calling cubit on invalid submit',
    (tester) async {
      when(() => loginCubit.state).thenReturn(const LoginState());

      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(
        () => loginCubit.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    },
  );
}
