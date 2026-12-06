import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure_mapper.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

/// Firebase-backed implementation of [SubjectsRepository].
class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  static const int _batchDeleteLimit = 500;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('Please sign in to continue.');
    }
    return uid;
  }

  CollectionReference<Map<String, Object?>> _subjectsCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('subjects');

  CollectionReference<Map<String, Object?>> _notesCollection(
    String uid,
    String subjectId,
  ) => _subjectsCollection(uid).doc(subjectId).collection('notes');

  @override
  Stream<List<Subject>> watchSubjects() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream<List<Subject>>.error(
        const AuthFailure('Please sign in to continue.'),
      );
    }

    return _subjectsCollection(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubjectModel.fromMap(doc.id, doc.data()).toEntity())
              .toList(growable: false),
        )
        .handleError((Object error, StackTrace stackTrace) {
          if (error is FirebaseException) {
            throw mapFirestoreFailure(error);
          }
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  @override
  Future<Subject> getSubject(String subjectId) async {
    final uid = _uid;
    try {
      final doc = await _subjectsCollection(uid).doc(subjectId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('Subject not found');
      }
      return SubjectModel.fromMap(doc.id, data).toEntity();
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'Subject not found');
    }
  }

  @override
  Future<Subject> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final uid = _uid;
    final docRef = _subjectsCollection(uid).doc();
    final model = SubjectModel(
      id: docRef.id,
      name: name,
      colorValue: colorValue,
      createdAt: DateTime.now(),
    );

    try {
      await awaitQueuedWrite(docRef.set(model.toCreateMap()));
      return model.toEntity();
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e);
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    final uid = _uid;
    try {
      await awaitQueuedWrite(
        _subjectsCollection(uid)
            .doc(subjectId)
            .update(<String, Object?>{'name': name}),
      );
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'Subject not found');
    }
  }

  @override
  Future<int> countNotes(String subjectId) async {
    final uid = _uid;
    try {
      final snapshot = await _notesCollection(uid, subjectId).get();
      return snapshot.docs.length;
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e);
    }
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final uid = _uid;
    try {
      final notesSnapshot = await _notesCollection(uid, subjectId).get();
      final docs = notesSnapshot.docs;
      for (var i = 0; i < docs.length; i += _batchDeleteLimit) {
        final batch = _firestore.batch();
        final end = i + _batchDeleteLimit < docs.length
            ? i + _batchDeleteLimit
            : docs.length;
        for (final doc in docs.sublist(i, end)) {
          batch.delete(doc.reference);
        }
        await awaitQueuedWrite(batch.commit());
      }
      await awaitQueuedWrite(_subjectsCollection(uid).doc(subjectId).delete());
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'Subject not found');
    }
  }
}
