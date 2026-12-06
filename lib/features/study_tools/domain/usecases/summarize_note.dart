import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';

/// Generates a note summary via AI and persists it to Firestore.
class SummarizeNote {
  const SummarizeNote(this._aiRepository, this._notesRepository);

  final StudyAiRepository _aiRepository;
  final NotesRepository _notesRepository;

  Future<String> call(Note note) async {
    if (note.content.trim().length < AiConfig.minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    final summary = await _aiRepository.summarize(note);
    await _notesRepository.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
