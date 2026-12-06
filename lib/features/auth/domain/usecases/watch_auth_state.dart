import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Observes authentication state changes across the app lifecycle.
class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}
