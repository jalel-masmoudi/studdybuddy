/// Pure-Dart validation helpers for auth and profile forms.
abstract final class AuthValidators {
  static const int minDisplayNameLength = 2;
  static const int maxDisplayNameLength = 40;
  static const int minPasswordLength = 8;
  static const int maxEmailLength = 254;

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Normalizes user email input before validation or submission.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Validates a student's display name (2–40 chars after trimming).
  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Display name is required';
    }
    if (trimmed.length < minDisplayNameLength ||
        trimmed.length > maxDisplayNameLength) {
      return 'Display name must be 2–40 characters';
    }
    return null;
  }

  /// Validates an email address format and length.
  static String? validateEmail(String? value) {
    final normalized = normalizeEmail(value ?? '');
    if (normalized.isEmpty) {
      return 'Email is required';
    }
    if (normalized.length > maxEmailLength ||
        !_emailPattern.hasMatch(normalized)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates a new account password (at least 8 characters).
  static String? validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password is required';
    }
    if (raw.length < minPasswordLength) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  /// Validates a login password without leaking registration policy details.
  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  /// Validates that confirmation matches the entered password.
  static String? validateConfirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password';
    }
    if (raw != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
