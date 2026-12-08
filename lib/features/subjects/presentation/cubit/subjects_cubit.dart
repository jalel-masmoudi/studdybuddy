import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

/// Manages the live subjects list and subject CRUD actions.
class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._countSubjectNotes,
    this._deleteSubject,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final CountSubjectNotes _countSubjectNotes;
  final DeleteSubject _deleteSubject;

  StreamSubscription<List<Subject>>? _subscription;

  /// Starts listening to the student's subjects stream.
  Future<void> watch() async {
    await _subscription?.cancel();
    if (isClosed) {
      return;
    }
    emit(state.copyWith(status: SubjectsStatus.loading));

    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) {
          return;
        }
        emit(SubjectsState(status: SubjectsStatus.success, subjects: subjects));
      },
      onError: (Object error, StackTrace _) {
        if (isClosed) {
          return;
        }
        final message = error is Failure
            ? error.message
            : 'Could not load subjects.';
        emit(
          SubjectsState(status: SubjectsStatus.failure, errorMessage: message),
        );
      },
    );
  }

  /// Creates a new subject with [name] and ARGB [colorValue].
  Future<bool> createSubject({required String name, required int colorValue}) =>
      _runMutation(() => _createSubject(name: name, colorValue: colorValue));

  /// Renames an existing subject.
  Future<bool> renameSubject({
    required String subjectId,
    required String name,
  }) => _runMutation(() => _renameSubject(subjectId: subjectId, name: name));

  /// Returns how many notes exist under [subjectId], or `null` if lookup fails.
  Future<int?> countNotes(String subjectId) async {
    if (state.actionErrorMessage != null) {
      emit(state.copyWith());
    }
    try {
      return await _countSubjectNotes(subjectId);
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(state.copyWith(actionErrorMessage: failure.message));
      }
      return null;
    }
  }

  /// Deletes [subjectId] and all its nested notes.
  Future<bool> deleteSubject(String subjectId) =>
      _runMutation(() => _deleteSubject(subjectId));

  Future<bool> _runMutation(Future<void> Function() action) async {
    emit(state.copyWith(isMutating: true));
    try {
      await action();
      if (isClosed) {
        return true;
      }
      emit(state.copyWith(isMutating: false));
      return true;
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
          ),
        );
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
