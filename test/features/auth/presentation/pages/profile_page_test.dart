import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';

class _MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late _MockProfileCubit profileCubit;

  setUp(() async {
    await sl.reset();
    profileCubit = _MockProfileCubit();
    when(() => profileCubit.loadProfile()).thenAnswer((_) async {});
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject() =>
      MaterialApp(theme: AppTheme.lightTheme, home: const ProfilePage());

  testWidgets('renders loading indicator when ProfileStatus.loading', (
    tester,
  ) async {
    when(() => profileCubit.state)
        .thenReturn(const ProfileState(status: ProfileStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets(
    'renders error state with retry button on ProfileStatus.failure',
    (tester) async {
      when(() => profileCubit.state).thenReturn(
        const ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('No connection. Try again.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      verify(() => profileCubit.loadProfile()).called(2);
    },
  );

  testWidgets(
    'renders avatar initial, editable name, read-only email, and actions',
    (tester) async {
      const user = AppUser(
        id: 'uid-1',
        email: 'sara@uni.edu',
        displayName: 'Sara Ali',
      );
      when(() => profileCubit.state).thenReturn(
        const ProfileState(status: ProfileStatus.success, user: user),
      );

      await tester.pumpWidget(buildSubject());

      expect(find.text('S'), findsOneWidget);
      expect(find.text('sara@uni.edu'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    },
  );
}
