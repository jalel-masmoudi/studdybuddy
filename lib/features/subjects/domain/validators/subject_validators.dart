import '../constants/subject_palette.dart';

/// Pure-Dart validation helpers for subjects.
abstract final class SubjectValidators {
  static const int minNameLength = 1;
  static const int maxNameLength = 40;

  /// Validates a subject name (1–40 chars after trimming).
  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Subject name is required';
    }
    if (trimmed.length > maxNameLength) {
      return 'Subject name must be 40 characters or fewer';
    }
    return null;
  }

  /// Validates that [colorValue] belongs to the fixed 8-color palette.
  static String? validateColor(int colorValue) {
    if (!SubjectPalette.colors.contains(colorValue)) {
      return 'Choose a color from the palette';
    }
    return null;
  }
}
