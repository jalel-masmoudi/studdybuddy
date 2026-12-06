import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

/// Load lifecycle status for the student profile screen.
enum ProfileStatus { initial, loading, success, failure }

/// Immutable state emitted by `ProfileCubit`.
class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.errorMessage,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.actionErrorMessage,
    this.isSignedOut = false,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? errorMessage;
  final bool isSubmitting;
  final String? feedbackMessage;
  final String? actionErrorMessage;
  final bool isSignedOut;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    String? errorMessage,
    bool? isSubmitting,
    String? feedbackMessage,
    String? actionErrorMessage,
    bool? isSignedOut,
  }) => ProfileState(
    status: status ?? this.status,
    user: user ?? this.user,
    errorMessage: errorMessage,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    feedbackMessage: feedbackMessage,
    actionErrorMessage: actionErrorMessage,
    isSignedOut: isSignedOut ?? this.isSignedOut,
  );

  @override
  List<Object?> get props => [
    status,
    user,
    errorMessage,
    isSubmitting,
    feedbackMessage,
    actionErrorMessage,
    isSignedOut,
  ];
}
