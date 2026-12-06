/// Pure-Dart validation helpers for note titles and content.
abstract final class NoteValidators {
  static const int minTitleLength = 1;
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  /// Validates a note title (1–80 chars after trimming).
  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Title is required';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title must be 80 characters or fewer';
    }
    return null;
  }

  /// Validates note content length (0–20 000 chars).
  static String? validateContent(String? value) {
    final raw = value ?? '';
    if (raw.length > maxContentLength) {
      return 'Content must be 20 000 characters or fewer';
    }
    return null;
  }
}
