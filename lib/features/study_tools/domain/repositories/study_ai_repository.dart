import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Contract for generating study materials from a single note.
abstract interface class StudyAiRepository {
  /// Generates a 3–6 bullet summary of [note] in the note's language.
  Future<String> summarize(Note note);

  /// Generates a 5-question multiple-choice quiz for [note].
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Generates an 8-card flashcard deck for [note].
  Future<List<Flashcard>> generateFlashcards(Note note);
}
