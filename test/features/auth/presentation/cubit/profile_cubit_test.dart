import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/fetch_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class _MockFetchCurrentUser extends Mock implements FetchCurrentUser {}

class _MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class _MockSignOut extends Mock implements SignOut {}

void main() {
  late _MockFetchCurrentUser fetchCurrentUser;
  late _MockUpdateDisplayName updateDisplayName;
  late _MockSignOut signOut;

  setUp(() {
    fetchCurrentUser = _MockFetchCurrentUser();
    updateDisplayName = _MockUpdateDisplayName();
    signOut = _MockSignOut();
  });

  const user = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara',
  );
  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'student@uni.edu',
    displayName: 'Sara Benali',
  );

  ProfileCubit buildCubit() =>
      ProfileCubit(fetchCurrentUser, updateDisplayName, signOut);

  blocTest<ProfileCubit, ProfileState>(
    'loadProfile emits [loading, success] when FetchCurrentUser succeeds',
    build: () {
      when(() => fetchCurrentUser()).thenAnswer((_) async => user);
      return buildCubit();
    },
    act: (cubit) => cubit.loadProfile(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: user),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'loadProfile emits [loading, failure] when FetchCurrentUser fails',
    build: () {
      when(() => fetchCurrentUser())
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    act: (cubit) => cubit.loadProfile(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'saveDisplayName updates user and emits feedback on success',
    build: () {
      when(() => updateDisplayName(displayName: 'Sara Benali'))
          .thenAnswer((_) async => updatedUser);
      return buildCubit();
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.saveDisplayName('Sara Benali'),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        isSubmitting: true,
      ),
      ProfileState(
        status: ProfileStatus.success,
        user: updatedUser,
        feedbackMessage: 'Display name updated',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'saveDisplayName emits actionErrorMessage when UpdateDisplayName fails',
    build: () {
      when(() => updateDisplayName(displayName: 'Sara Benali'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.saveDisplayName('Sara Benali'),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        isSubmitting: true,
      ),
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        actionErrorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits isSignedOut on success',
    build: () {
      when(() => signOut()).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        isSubmitting: true,
      ),
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        isSignedOut: true,
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits actionErrorMessage on failure',
    build: () {
      when(() => signOut()).thenThrow(const AuthFailure('Sign out failed'));
      return buildCubit();
    },
    seed: () => const ProfileState(status: ProfileStatus.success, user: user),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        isSubmitting: true,
      ),
      ProfileState(
        status: ProfileStatus.success,
        user: user,
        actionErrorMessage: 'Sign out failed',
      ),
    ],
  );
}
