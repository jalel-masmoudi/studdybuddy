import '../entities/subject.dart';

/// Contract for CRUD operations on a student's subjects.
abstract interface class SubjectsRepository {
  /// Streams subjects sorted by creation time ascending.
  Stream<List<Subject>> watchSubjects();

  /// Fetches a single subject by [subjectId].
  Future<Subject> getSubject(String subjectId);

  /// Creates a new subject with [name] and ARGB [colorValue].
  Future<Subject> createSubject({
    required String name,
    required int colorValue,
  });

  /// Renames an existing subject.
  Future<void> renameSubject({required String subjectId, required String name});

  /// Counts the notes inside [subjectId] for delete confirmation.
  Future<int> countNotes(String subjectId);

  /// Deletes [subjectId] and all of its nested notes.
  Future<void> deleteSubject(String subjectId);
}
