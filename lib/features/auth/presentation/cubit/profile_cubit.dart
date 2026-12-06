import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/fetch_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import 'profile_state.dart';

/// Manages loading the profile, updating display name, and signing out.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._fetchCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final FetchCurrentUser _fetchCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  /// Loads the authenticated student's profile.
  Future<void> loadProfile() async {
    emit(const ProfileState(status: ProfileStatus.loading));
    try {
      final user = await _fetchCurrentUser();
      if (isClosed) {
        return;
      }
      emit(ProfileState(status: ProfileStatus.success, user: user));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Saves a validated [displayName] to Firestore and Auth profile.
  Future<void> saveDisplayName(String displayName) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _updateDisplayName(displayName: displayName);
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: ProfileStatus.success,
          user: updated,
          isSubmitting: false,
          feedbackMessage: 'Display name updated',
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          isSubmitting: false,
          actionErrorMessage: failure.message,
        ),
      );
    }
  }

  /// Signs out the current student.
  Future<void> signOut() async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _signOut();
      if (isClosed) {
        return;
      }
      emit(state.copyWith(isSubmitting: false, isSignedOut: true));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          isSubmitting: false,
          actionErrorMessage: failure.message,
        ),
      );
    }
  }
}
