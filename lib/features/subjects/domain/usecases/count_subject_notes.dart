import '../repositories/subjects_repository.dart';

/// Counts the notes inside a subject prior to deletion confirmation.
class CountSubjectNotes {
  const CountSubjectNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) => _repository.countNotes(subjectId);
}
