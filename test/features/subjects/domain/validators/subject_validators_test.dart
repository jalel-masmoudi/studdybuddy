import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/domain/constants/subject_palette.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

void main() {
  group('SubjectPalette', () {
    test('contains exactly 8 unique colors', () {
      expect(SubjectPalette.colors.length, 8);
      expect(SubjectPalette.colors.toSet().length, 8);
    });
  });

  group('SubjectValidators.validateName', () {
    test('returns error when empty or whitespace only', () {
      expect(SubjectValidators.validateName(''), isNotNull);
      expect(SubjectValidators.validateName('   '), isNotNull);
    });

    test('returns error when trimmed length exceeds 40 chars', () {
      expect(SubjectValidators.validateName('A' * 41), isNotNull);
    });

    test('returns null for valid names between 1 and 40 trimmed chars', () {
      expect(SubjectValidators.validateName('A'), isNull);
      expect(SubjectValidators.validateName('  Algorithms  '), isNull);
      expect(SubjectValidators.validateName('A' * 40), isNull);
    });
  });
}
