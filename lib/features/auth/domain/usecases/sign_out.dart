import '../repositories/auth_repository.dart';

/// Signs out the current student.
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
