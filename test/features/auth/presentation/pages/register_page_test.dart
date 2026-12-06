import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

class _MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late _MockRegisterCubit registerCubit;

  setUp(() async {
    await sl.reset();
    registerCubit = _MockRegisterCubit();
    sl.registerFactory<RegisterCubit>(() => registerCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() =>
      MaterialApp(theme: AppTheme.lightTheme, home: const RegisterPage());

  testWidgets('renders progress indicator and disables button when loading', (
    tester,
  ) async {
    when(() => registerCubit.state)
        .thenReturn(const RegisterState(status: RegisterStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows error snackbar when registration fails', (tester) async {
    when(() => registerCubit.state).thenReturn(const RegisterState());
    whenListen(
      registerCubit,
      Stream<RegisterState>.fromIterable([
        const RegisterState(status: RegisterStatus.loading),
        const RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ]),
      initialState: const RegisterState(),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
  });

  testWidgets('shows field errors and makes no call when form is invalid', (
    tester,
  ) async {
    when(() => registerCubit.state).thenReturn(const RegisterState());

    await tester.pumpWidget(buildSubject());
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Display name is required'), findsOneWidget);
    verifyNever(
      () => registerCubit.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    );
  });
}
