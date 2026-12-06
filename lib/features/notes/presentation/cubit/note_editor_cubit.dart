import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import 'note_editor_state.dart';

/// Manages loading, creating, editing, and deleting a single note.
class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  /// Marks the editor ready for creating a brand-new note.
  void initNew() {
    emit(const NoteEditorState(status: NoteEditorStatus.ready));
  }

  /// Loads an existing note for editing.
  Future<void> loadNote({
    required String subjectId,
    required String noteId,
  }) async {
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) {
        return;
      }
      emit(NoteEditorState(status: NoteEditorStatus.ready, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Creates or updates a note depending on whether [noteId] is provided.
  Future<void> saveNote({
    required String subjectId,
    String? noteId,
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      if (noteId == null) {
        final created = await _createNote(
          subjectId: subjectId,
          title: title,
          content: content,
        );
        if (isClosed) {
          return;
        }
        emit(NoteEditorState(status: NoteEditorStatus.saved, note: created));
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
        if (isClosed) {
          return;
        }
        emit(state.copyWith(status: NoteEditorStatus.saved));
      }
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          actionErrorMessage: failure.message,
        ),
      );
    }
  }

  /// Deletes an existing note.
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) {
        return;
      }
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          actionErrorMessage: failure.message,
        ),
      );
    }
  }
}
