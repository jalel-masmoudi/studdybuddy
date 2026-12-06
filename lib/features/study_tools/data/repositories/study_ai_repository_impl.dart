import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../parsers/study_ai_response_parser.dart';

/// Firebase AI Logic (Gemini) implementation of [StudyAiRepository].
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._ai);

  final FirebaseAI _ai;

  static const String _summaryInstruction =
      'Summarize the student note into 3 to 6 concise bullet points '
      'starting each line with "- ". Respond in the exact same language as '
      'the note. Output only the bullet points.';

  static const String _quizInstruction =
      'Create exactly 5 multiple-choice questions based strictly on the '
      'student note. Each question must have exactly 4 distinct options, '
      'correctIndex between 0 and 3, and a one-sentence explanation. '
      'Use the exact same language as the note.';

  static const String _flashcardsInstruction =
      'Create exactly 8 active-recall flashcards based strictly on the '
      'student note. Each front must be a focused question or term, and each '
      'back must be a concise answer of at most 30 words. Use the exact same '
      'language as the note.';

  static final Schema _quizSchema = Schema.object(
    properties: <String, Schema>{
      'questions': Schema.array(
        minItems: AiConfig.quizSize,
        maxItems: AiConfig.quizSize,
        items: Schema.object(
          properties: <String, Schema>{
            'question': Schema.string(),
            'options': Schema.array(
              minItems: 4,
              maxItems: 4,
              items: Schema.string(),
            ),
            'correctIndex': Schema.integer(minimum: 0, maximum: 3),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _flashcardsSchema = Schema.object(
    properties: <String, Schema>{
      'cards': Schema.array(
        minItems: AiConfig.flashcardCount,
        maxItems: AiConfig.flashcardCount,
        items: Schema.object(
          properties: <String, Schema>{
            'front': Schema.string(),
            'back': Schema.string(),
          },
        ),
      ),
    },
  );

  @override
  Future<String> summarize(Note note) async {
    final model = _ai.generativeModel(model: AiConfig.model);
    final prompt = _buildNotePrompt(_summaryInstruction, note);
    final text = await _generateText(model, prompt);
    return StudyAiResponseParser.parseSummary(text);
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    final model = _ai.generativeModel(
      model: AiConfig.model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _quizSchema,
      ),
    );
    final prompt = _buildNotePrompt(_quizInstruction, note);
    final text = await _generateText(model, prompt);
    return StudyAiResponseParser.parseQuiz(text);
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    final model = _ai.generativeModel(
      model: AiConfig.model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: _flashcardsSchema,
      ),
    );
    final prompt = _buildNotePrompt(_flashcardsInstruction, note);
    final text = await _generateText(model, prompt);
    return StudyAiResponseParser.parseFlashcards(text);
  }

  // Only title and content are ever forwarded to the model (no user metadata).
  String _buildNotePrompt(String instruction, Note note) =>
      '$instruction\n\nTitle: ${note.title}\n\nNote:\n${note.content}';

  Future<String?> _generateText(GenerativeModel model, String prompt) async {
    try {
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text;
    } on QuotaExceeded {
      throw const AiFailure('AI is busy right now. Try again later.');
    } on ServerException {
      throw const AiFailure('AI is busy right now. Try again later.');
    } on FirebaseAIException catch (e) {
      final lower = e.message.toLowerCase();
      if (lower.contains('quota') || lower.contains('429')) {
        throw const AiFailure('AI is busy right now. Try again later.');
      }
      throw const AiFailure("AI couldn't generate this. Try again.");
    } on Failure {
      rethrow;
    } catch (_) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
  }
}
