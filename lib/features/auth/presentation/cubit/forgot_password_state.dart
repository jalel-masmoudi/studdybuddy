import 'package:equatable/equatable.dart';

/// Lifecycle status for the password reset request flow.
enum ForgotPasswordStatus { initial, loading, success, failure }

/// Immutable state emitted by `ForgotPasswordCubit`.
class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.successMessage,
    this.errorMessage,
  });

  final ForgotPasswordStatus status;
  final String? successMessage;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, successMessage, errorMessage];
}
