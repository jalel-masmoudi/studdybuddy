import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

void main() {
  group('NoteModel', () {
    test('fromMap and toEntity map all note fields cleanly', () {
      final updatedAt = DateTime(2026, 12, 2, 14, 30);
      final summaryUpdatedAt = DateTime(2026, 12, 2, 14, 0);
      final model = NoteModel.fromMap(
        id: 'note-1',
        subjectId: 'sub-1',
        data: {
          'title': 'OSI Model',
          'content': 'Layer 1 to 7',
          'summary': '- Physical\n- Data link',
          'summaryUpdatedAt': Timestamp.fromDate(summaryUpdatedAt),
          'updatedAt': Timestamp.fromDate(updatedAt),
        },
      );

      expect(
        model.toEntity(),
        Note(
          id: 'note-1',
          subjectId: 'sub-1',
          title: 'OSI Model',
          content: 'Layer 1 to 7',
          summary: '- Physical\n- Data link',
          summaryUpdatedAt: summaryUpdatedAt,
          updatedAt: updatedAt,
        ),
      );
    });

    test('toCreateMap writes title, content, and server timestamps', () {
      const model = NoteModel(
        id: 'note-1',
        subjectId: 'sub-1',
        title: 'OSI Model',
        content: 'Layer 1 to 7',
      );

      final map = model.toCreateMap();

      expect(map['title'], 'OSI Model');
      expect(map['content'], 'Layer 1 to 7');
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['updatedAt'], isA<FieldValue>());
      expect(map.containsKey('summary'), isFalse);
    });
  });
}
