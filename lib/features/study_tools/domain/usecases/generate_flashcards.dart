import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';

/// Generates an 8-card flashcard deck from a note.
class GenerateFlashcards {
  const GenerateFlashcards(this._repository);

  final StudyAiRepository _repository;

  Future<List<Flashcard>> call(Note note) async {
    if (note.content.trim().length < AiConfig.minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    return _repository.generateFlashcards(note);
  }
}
