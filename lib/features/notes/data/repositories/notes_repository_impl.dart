import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/firestore_failure_mapper.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

/// Firebase-backed implementation of [NotesRepository].
class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('Please sign in to continue.');
    }
    return uid;
  }

  CollectionReference<Map<String, Object?>> _notesCollection(
    String uid,
    String subjectId,
  ) => _firestore
      .collection('users')
      .doc(uid)
      .collection('subjects')
      .doc(subjectId)
      .collection('notes');

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream<List<Note>>.error(
        const AuthFailure('Please sign in to continue.'),
      );
    }

    return _notesCollection(uid, subjectId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => NoteModel.fromMap(
                  id: doc.id,
                  subjectId: subjectId,
                  data: doc.data(),
                ).toEntity(),
              )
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
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _uid;
    try {
      final doc = await _notesCollection(uid, subjectId).doc(noteId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromMap(
        id: doc.id,
        subjectId: subjectId,
        data: data,
      ).toEntity();
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'This note was deleted');
    }
  }

  @override
  Future<Note> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final uid = _uid;
    final docRef = _notesCollection(uid, subjectId).doc();
    final model = NoteModel(
      id: docRef.id,
      subjectId: subjectId,
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );

    try {
      await awaitQueuedWrite(docRef.set(model.toCreateMap()));
      return model.toEntity();
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e);
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final uid = _uid;
    try {
      await awaitQueuedWrite(
        _notesCollection(uid, subjectId).doc(noteId).update(<String, Object?>{
          'title': title,
          'content': content,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'This note was deleted');
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    final uid = _uid;
    try {
      await _notesCollection(uid, subjectId).doc(noteId).update(
        <String, Object?>{
          'summary': summary,
          'summaryUpdatedAt': FieldValue.serverTimestamp(),
        },
      );
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'This note was deleted');
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _uid;
    try {
      await awaitQueuedWrite(
        _notesCollection(uid, subjectId).doc(noteId).delete(),
      );
    } on FirebaseException catch (e) {
      throw mapFirestoreFailure(e, notFoundMessage: 'This note was deleted');
    }
  }
}
