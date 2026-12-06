import 'package:equatable/equatable.dart';

/// Lifecycle status for the login flow.
enum LoginStatus { initial, loading, success, failure }

/// Immutable state emitted by `LoginCubit`.
class LoginState extends Equatable {
  const LoginState({this.status = LoginStatus.initial, this.errorMessage});

  final LoginStatus status;
  final String? errorMessage;

  LoginState copyWith({LoginStatus? status, String? errorMessage}) =>
      LoginState(status: status ?? this.status, errorMessage: errorMessage);

  @override
  List<Object?> get props => [status, errorMessage];
}
