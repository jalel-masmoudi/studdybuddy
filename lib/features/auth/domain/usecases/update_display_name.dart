import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// Updates the signed-in student's display name after validation.
class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String displayName}) async {
    final nameError = AuthValidators.validateDisplayName(displayName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }
    return _repository.updateDisplayName(displayName: displayName.trim());
  }
}
