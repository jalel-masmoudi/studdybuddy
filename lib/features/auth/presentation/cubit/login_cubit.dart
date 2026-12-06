import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'login_state.dart';

/// Manages sign-in submission and error feedback on the login screen.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  /// Attempts to sign in the student with [email] and [password].
  Future<void> signIn({required String email, required String password}) async {
    emit(const LoginState(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) {
        return;
      }
      emit(const LoginState(status: LoginStatus.success));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        LoginState(status: LoginStatus.failure, errorMessage: failure.message),
      );
    }
  }
}
