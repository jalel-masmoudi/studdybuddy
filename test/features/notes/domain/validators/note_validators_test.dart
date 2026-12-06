import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';

void main() {
  group('NoteValidators.validateTitle', () {
    test('returns error when empty or longer than 80 chars', () {
      expect(NoteValidators.validateTitle(''), isNotNull);
      expect(NoteValidators.validateTitle('   '), isNotNull);
      expect(NoteValidators.validateTitle('A' * 81), isNotNull);
    });

    test('returns null for valid titles from 1 to 80 trimmed chars', () {
      expect(NoteValidators.validateTitle('A'), isNull);
      expect(NoteValidators.validateTitle('  TCP/IP Basics  '), isNull);
      expect(NoteValidators.validateTitle('A' * 80), isNull);
    });
  });

  group('NoteValidators.validateContent', () {
    test('returns error when exceeding 20000 characters', () {
      expect(NoteValidators.validateContent('A' * 20001), isNotNull);
    });

    test('allows empty content and content up to 20000 characters', () {
      expect(NoteValidators.validateContent(''), isNull);
      expect(NoteValidators.validateContent('A' * 20000), isNull);
    });
  });
}
