import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';

/// Streams the student's subjects sorted oldest first.
class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
