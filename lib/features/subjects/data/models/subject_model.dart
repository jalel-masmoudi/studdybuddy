import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';

/// Data model mapping between Firestore `subjects` documents and [Subject].
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  /// Creates a [SubjectModel] from a Firestore document snapshot map.
  factory SubjectModel.fromMap(String id, Map<String, Object?> data) {
    final timestamp = data['createdAt'];
    return SubjectModel(
      id: id,
      name: (data['name'] as String?) ?? '',
      colorValue: (data['colorValue'] as int?) ?? 0xFF3B5BF5,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }

  /// Serializes the initial subject payload with a server creation timestamp.
  Map<String, Object?> toCreateMap() => <String, Object?>{
    'name': name,
    'colorValue': colorValue,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Converts this data model into a pure domain [Subject].
  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
