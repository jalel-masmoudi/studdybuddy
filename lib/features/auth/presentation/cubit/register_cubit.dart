import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import 'register_state.dart';

/// Manages student account creation and profile initialization.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  /// Registers a new student account and writes their Firestore profile.
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    emit(const RegisterState(status: RegisterStatus.loading));
    try {
      await _register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) {
        return;
      }
      emit(const RegisterState(status: RegisterStatus.success));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
