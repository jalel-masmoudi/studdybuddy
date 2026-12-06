import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Fetches the current student's profile from storage.
class FetchCurrentUser {
  const FetchCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call() => _repository.fetchCurrentUser();
}
