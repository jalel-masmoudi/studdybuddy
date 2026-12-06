import '../../../../core/error/failure.dart';
import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

/// Creates a new subject after validating its name and palette color.
class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<Subject> call({required String name, required int colorValue}) async {
    final nameError = SubjectValidators.validateName(name);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }
    final colorError = SubjectValidators.validateColor(colorValue);
    if (colorError != null) {
      throw ValidationFailure(colorError);
    }
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
