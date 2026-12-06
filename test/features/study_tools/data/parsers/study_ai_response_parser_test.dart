import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/parsers/study_ai_response_parser.dart';

void main() {
  group('StudyAiResponseParser.parseQuiz', () {
    test('parses valid JSON into 5 QuizQuestions', () {
      final rawJson = jsonEncode({
        'questions': List.generate(
          5,
          (i) => {
            'question': 'Question $i?',
            'options': ['Option A', 'Option B', 'Option C', 'Option D'],
            'correctIndex': i % 4,
            'explanation': 'Because option ${i % 4} is right.',
          },
        ),
      });

      final questions = StudyAiResponseParser.parseQuiz(rawJson);

      expect(questions.length, 5);
      expect(questions.first.question, 'Question 0?');
      expect(questions.first.options.length, 4);
      expect(questions[1].correctIndex, 1);
    });

    test('throws AiFailure for malformed JSON or invalid question count', () {
      expect(
        () => StudyAiResponseParser.parseQuiz('not json'),
        throwsA(isA<AiFailure>()),
      );

      final tooFew = jsonEncode({
        'questions': [
          {
            'question': 'Q1?',
            'options': ['A', 'B', 'C', 'D'],
            'correctIndex': 0,
            'explanation': 'Why.',
          },
        ],
      });
      expect(
        () => StudyAiResponseParser.parseQuiz(tooFew),
        throwsA(isA<AiFailure>()),
      );

      final badIndex = jsonEncode({
        'questions': List.generate(
          5,
          (_) => {
            'question': 'Q?',
            'options': ['A', 'B', 'C', 'D'],
            'correctIndex': 5,
            'explanation': 'Why.',
          },
        ),
      });
      expect(
        () => StudyAiResponseParser.parseQuiz(badIndex),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  group('StudyAiResponseParser.parseFlashcards', () {
    test('parses valid JSON into 8 Flashcards', () {
      final rawJson = jsonEncode({
        'cards': List.generate(
          8,
          (i) => {'front': 'Front $i', 'back': 'Back $i'},
        ),
      });

      final cards = StudyAiResponseParser.parseFlashcards(rawJson);

      expect(cards.length, 8);
      expect(cards.first.front, 'Front 0');
      expect(cards.last.back, 'Back 7');
    });

    test('throws AiFailure when flashcard count is not 8 or JSON invalid', () {
      expect(
        () => StudyAiResponseParser.parseFlashcards('{bad'),
        throwsA(isA<AiFailure>()),
      );
      expect(
        () => StudyAiResponseParser.parseFlashcards(
          jsonEncode({
            'cards': [
              {'front': 'A', 'back': 'B'},
            ],
          }),
        ),
        throwsA(isA<AiFailure>()),
      );
    });
  });
}
