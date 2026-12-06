import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';

/// Fetches a single subject by ID.
class GetSubject {
  const GetSubject(this._repository);

  final SubjectsRepository _repository;

  Future<Subject> call(String subjectId) => _repository.getSubject(subjectId);
}
