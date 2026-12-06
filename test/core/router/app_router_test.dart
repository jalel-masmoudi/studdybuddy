import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

class _MockWatchAuthState extends Mock implements WatchAuthState {}

class _MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class _MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late _MockGetCurrentUser getCurrentUser;
  late _MockWatchAuthState watchAuthState;
  late _MockLoginCubit loginCubit;
  late _MockSubjectsCubit subjectsCubit;
  late StreamController<AppUser?> authController;

  const user = AppUser(id: 'uid-1', email: 'sara@uni.edu', displayName: 'Sara');

  setUp(() async {
    await sl.reset();
    getCurrentUser = _MockGetCurrentUser();
    watchAuthState = _MockWatchAuthState();
    loginCubit = _MockLoginCubit();
    subjectsCubit = _MockSubjectsCubit();
    authController = StreamController<AppUser?>.broadcast();

    when(() => watchAuthState()).thenAnswer((_) => authController.stream);
    when(() => loginCubit.state).thenReturn(const LoginState());
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success, subjects: []),
    );
    when(() => subjectsCubit.watch()).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => loginCubit);
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() async {
    await authController.close();
    await sl.reset();
  });

  testWidgets('opens directly on /subjects when user is already signed in', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(user);
    final router = createAppRouter(
      getCurrentUser: getCurrentUser,
      watchAuthState: watchAuthState,
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Subjects'), findsWidgets);
    expect(find.text('Sign in'), findsNothing);
    router.dispose();
  });

  testWidgets('redirects signed-out user from protected routes to /login', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(null);
    final router = createAppRouter(
      getCurrentUser: getCurrentUser,
      watchAuthState: watchAuthState,
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    router.dispose();
  });

  testWidgets(
    'redirects to /login when auth stream emits null after sign out',
    (tester) async {
      AppUser? current = user;
      when(() => getCurrentUser()).thenAnswer((_) => current);
      final router = createAppRouter(
        getCurrentUser: getCurrentUser,
        watchAuthState: watchAuthState,
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.text('Subjects'), findsWidgets);

      current = null;
      authController.add(null);
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
      router.dispose();
    },
  );
}
