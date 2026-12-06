import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';

/// Generates a 5-question multiple-choice quiz from a note.
class GenerateQuiz {
  const GenerateQuiz(this._repository);

  final StudyAiRepository _repository;

  Future<List<QuizQuestion>> call(Note note) async {
    if (note.content.trim().length < AiConfig.minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    return _repository.generateQuiz(note);
  }
}
