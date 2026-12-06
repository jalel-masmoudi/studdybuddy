import '../entities/note.dart';

/// Contract for CRUD operations on notes within a subject.
abstract interface class NotesRepository {
  /// Streams notes inside [subjectId], newest updated first.
  Stream<List<Note>> watchNotes(String subjectId);

  /// Loads a single note or throws `NotFoundFailure` if deleted.
  Future<Note> getNote({required String subjectId, required String noteId});

  /// Creates a new note under [subjectId].
  Future<Note> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  /// Updates an existing note's title and content.
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  /// Saves an AI-generated summary onto the note.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });

  /// Deletes a note inside [subjectId].
  Future<void> deleteNote({required String subjectId, required String noteId});
}
