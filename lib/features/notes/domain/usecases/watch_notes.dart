import '../entities/note.dart';
import '../repositories/notes_repository.dart';

/// Streams the notes inside a subject, sorted newest first.
class WatchNotes {
  const WatchNotes(this._repository);

  final NotesRepository _repository;

  Stream<List<Note>> call(String subjectId) =>
      _repository.watchNotes(subjectId);
}
