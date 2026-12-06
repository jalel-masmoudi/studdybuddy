import 'package:equatable/equatable.dart';

/// Lifecycle status for the account registration flow.
enum RegisterStatus { initial, loading, success, failure }

/// Immutable state emitted by `RegisterCubit`.
class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.errorMessage,
  });

  final RegisterStatus status;
  final String? errorMessage;

  RegisterState copyWith({RegisterStatus? status, String? errorMessage}) =>
      RegisterState(status: status ?? this.status, errorMessage: errorMessage);

  @override
  List<Object?> get props => [status, errorMessage];
}
