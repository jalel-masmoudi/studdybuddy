import 'dart:convert';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';

/// Defensive pure-Dart parser for Gemini study tool responses.
abstract final class StudyAiResponseParser {
  static const String _invalidMessage = "AI couldn't generate this. Try again.";

  static const int maxSummaryLength = 10000;

  /// Validates and trims a generated summary response.
  static String parseSummary(String? rawText) {
    final trimmed = rawText?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length > maxSummaryLength) {
      throw const AiFailure(_invalidMessage);
    }
    return trimmed;
  }

  /// Parses and validates structured JSON into exactly [AiConfig.quizSize] questions.
  static List<QuizQuestion> parseQuiz(String? rawJson) {
    final decoded = _decodeJsonMap(rawJson);
    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List<Object?> ||
        rawQuestions.length != AiConfig.quizSize) {
      throw const AiFailure(_invalidMessage);
    }

    return rawQuestions.map(_parseQuestion).toList(growable: false);
  }

  /// Parses and validates structured JSON into [AiConfig.flashcardCount] flashcards.
  static List<Flashcard> parseFlashcards(String? rawJson) {
    final decoded = _decodeJsonMap(rawJson);
    final rawCards = decoded['cards'];
    if (rawCards is! List<Object?> ||
        rawCards.length != AiConfig.flashcardCount) {
      throw const AiFailure(_invalidMessage);
    }

    return rawCards.map(_parseFlashcard).toList(growable: false);
  }

  static Map<String, Object?> _decodeJsonMap(String? rawJson) {
    final trimmed = rawJson?.trim() ?? '';
    if (trimmed.isEmpty) {
      throw const AiFailure(_invalidMessage);
    }
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, Object?>) {
        return decoded;
      }
      throw const AiFailure(_invalidMessage);
    } on FormatException {
      throw const AiFailure(_invalidMessage);
    }
  }

  static QuizQuestion _parseQuestion(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const AiFailure(_invalidMessage);
    }
    final question = raw['question'];
    final rawOptions = raw['options'];
    final correctIndex = raw['correctIndex'];
    final explanation = raw['explanation'];

    if (question is! String ||
        question.trim().isEmpty ||
        rawOptions is! List<Object?> ||
        rawOptions.length != 4 ||
        correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex > 3 ||
        explanation is! String ||
        explanation.trim().isEmpty) {
      throw const AiFailure(_invalidMessage);
    }

    final options = <String>[];
    for (final option in rawOptions) {
      if (option is! String || option.trim().isEmpty) {
        throw const AiFailure(_invalidMessage);
      }
      options.add(option.trim());
    }

    return QuizQuestion(
      question: question.trim(),
      options: List<String>.unmodifiable(options),
      correctIndex: correctIndex,
      explanation: explanation.trim(),
    );
  }

  static Flashcard _parseFlashcard(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const AiFailure(_invalidMessage);
    }
    final front = raw['front'];
    final back = raw['back'];
    if (front is! String ||
        front.trim().isEmpty ||
        back is! String ||
        back.trim().isEmpty) {
      throw const AiFailure(_invalidMessage);
    }
    return Flashcard(front: front.trim(), back: back.trim());
  }
}
