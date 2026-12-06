import '../repositories/subjects_repository.dart';

/// Deletes a subject and all of its nested notes.
class DeleteSubject {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call(String subjectId) => _repository.deleteSubject(subjectId);
}
