import '../entities/note.dart';
import '../repositories/notes_repository.dart';

/// Fetches a single note by subject and note ID.
class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({required String subjectId, required String noteId}) =>
      _repository.getNote(subjectId: subjectId, noteId: noteId);
}
