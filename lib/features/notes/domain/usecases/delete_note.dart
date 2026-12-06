import '../repositories/notes_repository.dart';

/// Deletes a note inside a subject.
class DeleteNote {
  const DeleteNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({required String subjectId, required String noteId}) =>
      _repository.deleteNote(subjectId: subjectId, noteId: noteId);
}
