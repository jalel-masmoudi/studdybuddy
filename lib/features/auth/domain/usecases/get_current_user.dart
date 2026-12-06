import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Reads the synchronously cached current user for routing and session checks.
class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  AppUser? call() => _repository.currentUser;
}
