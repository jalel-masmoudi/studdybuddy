import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

void main() {
  group('SubjectModel', () {
    test('fromMap and toEntity map Firestore fields to Subject', () {
      final createdAt = DateTime(2026, 12, 1, 10);
      final model = SubjectModel.fromMap('sub-1', {
        'name': 'Networks',
        'colorValue': 0xFF3B5BF5,
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(
        model.toEntity(),
        Subject(
          id: 'sub-1',
          name: 'Networks',
          colorValue: 0xFF3B5BF5,
          createdAt: createdAt,
        ),
      );
    });

    test('toCreateMap sets name, colorValue, and server timestamp', () {
      const model = SubjectModel(
        id: 'sub-1',
        name: 'Networks',
        colorValue: 0xFF3B5BF5,
      );

      final map = model.toCreateMap();

      expect(map['name'], 'Networks');
      expect(map['colorValue'], 0xFF3B5BF5);
      expect(map['createdAt'], isA<FieldValue>());
    });
  });
}
