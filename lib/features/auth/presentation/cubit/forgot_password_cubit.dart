import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/send_password_reset.dart';
import 'forgot_password_state.dart';

/// Handles password reset email submission without disclosing account existence.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  static const String _sentMessage =
      'If an account exists, a reset email was sent';

  /// Requests a password reset email for [email].
  Future<void> sendResetLink({required String email}) async {
    emit(const ForgotPasswordState(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email: email);
      if (isClosed) {
        return;
      }
      emit(
        const ForgotPasswordState(
          status: ForgotPasswordStatus.success,
          successMessage: _sentMessage,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
