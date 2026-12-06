import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

/// Lifecycle status for creating, loading, saving, or deleting a note.
enum NoteEditorStatus {
  initial,
  loading,
  ready,
  saving,
  saved,
  deleted,
  notFound,
  failure,
}

/// Immutable state emitted by `NoteEditorCubit`.
class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.errorMessage,
    this.actionErrorMessage,
  });

  final NoteEditorStatus status;
  final Note? note;
  final String? errorMessage;
  final String? actionErrorMessage;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    String? errorMessage,
    String? actionErrorMessage,
  }) => NoteEditorState(
    status: status ?? this.status,
    note: note ?? this.note,
    errorMessage: errorMessage,
    actionErrorMessage: actionErrorMessage,
  );

  @override
  List<Object?> get props => [status, note, errorMessage, actionErrorMessage];
}
