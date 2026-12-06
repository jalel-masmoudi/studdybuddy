import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Data model mapping between Firestore `notes` documents and [Note].
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  /// Creates a [NoteModel] from a Firestore document snapshot map.
  factory NoteModel.fromMap({
    required String id,
    required String subjectId,
    required Map<String, Object?> data,
  }) {
    final rawUpdatedAt = data['updatedAt'];
    final rawSummaryUpdatedAt = data['summaryUpdatedAt'];

    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: (data['title'] as String?) ?? '',
      content: (data['content'] as String?) ?? '',
      summary: data['summary'] as String?,
      summaryUpdatedAt: rawSummaryUpdatedAt is Timestamp
          ? rawSummaryUpdatedAt.toDate()
          : null,
      updatedAt: rawUpdatedAt is Timestamp ? rawUpdatedAt.toDate() : null,
    );
  }

  /// Serializes initial note creation payload matching Firestore security rules.
  Map<String, Object?> toCreateMap() => <String, Object?>{
    'title': title,
    'content': content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Converts this data model into a pure domain [Note].
  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
