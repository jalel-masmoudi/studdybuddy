import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/domain/usecases/delete_subject.dart';
import '../../../subjects/domain/usecases/get_subject.dart';
import '../../../subjects/domain/usecases/rename_subject.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

/// Manages loading a subject's notes stream and subject-level actions.
class NotesCubit extends Cubit<NotesState> {
  NotesCubit(
    this._watchNotes,
    this._getSubject,
    this._renameSubject,
    this._deleteSubject,
  ) : super(const NotesState());

  final WatchNotes _watchNotes;
  final GetSubject _getSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;

  StreamSubscription<List<Note>>? _subscription;

  /// Loads [subjectId] details and subscribes to its notes stream.
  Future<void> load(String subjectId) async {
    await _subscription?.cancel();
    if (isClosed) {
      return;
    }
    emit(const NotesState(status: NotesStatus.loading));

    Subject? subject;
    try {
      subject = await _getSubject(subjectId);
    } on NotFoundFailure catch (failure) {
      if (!isClosed) {
        emit(
          NotesState(
            status: NotesStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return;
    } on AuthFailure catch (failure) {
      if (!isClosed) {
        emit(
          NotesState(
            status: NotesStatus.failure,
            errorMessage: failure.message,
          ),
        );
      }
      return;
    } on Failure {
      subject = null;
    }
    if (isClosed) {
      return;
    }

    _subscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) {
          return;
        }
        emit(
          NotesState(
            status: NotesStatus.success,
            subject: state.subject ?? subject,
            notes: notes,
          ),
        );
      },
      onError: (Object error, StackTrace _) {
        if (isClosed) {
          return;
        }
        final message = error is Failure
            ? error.message
            : 'Could not load notes.';
        emit(
          NotesState(
            status: NotesStatus.failure,
            subject: state.subject ?? subject,
            errorMessage: message,
          ),
        );
      },
    );
  }

  /// Renames the current subject and updates the local header immediately.
  Future<bool> renameSubject(String subjectId, String name) async {
    if (state.actionErrorMessage != null) {
      emit(state.copyWith());
    }
    try {
      await _renameSubject(subjectId: subjectId, name: name);
      if (isClosed) {
        return true;
      }
      final current = state.subject;
      emit(
        state.copyWith(
          subject: current == null
              ? null
              : Subject(
                  id: current.id,
                  name: name.trim(),
                  colorValue: current.colorValue,
                  createdAt: current.createdAt,
                ),
        ),
      );
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(actionErrorMessage: failure.message));
      }
      return false;
    }
  }

  /// Deletes the current subject and all its notes.
  Future<void> deleteSubject(String subjectId) async {
    if (state.actionErrorMessage != null) {
      emit(state.copyWith());
    }
    try {
      await _deleteSubject(subjectId);
      if (isClosed) {
        return;
      }
      emit(state.copyWith(subjectDeleted: true));
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(actionErrorMessage: failure.message));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
