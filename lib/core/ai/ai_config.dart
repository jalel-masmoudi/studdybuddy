/// Configuration constants for Firebase AI Logic.
abstract final class AiConfig {
  /// Active Gemini model verified against the Firebase AI Logic models page.
  static const String model = 'gemini-3.8-flash';

  static const int minNoteLength = 200;
  static const int quizSize = 5;
  static const int flashcardCount = 8;
}
