import 'package:equatable/equatable.dart';

import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/note.dart';

/// Lifecycle status for the subject notes list screen.
enum NotesStatus { initial, loading, success, failure }

/// Immutable state emitted by `NotesCubit`.
class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.subject,
    this.notes = const <Note>[],
    this.errorMessage,
    this.actionErrorMessage,
    this.subjectDeleted = false,
  });

  final NotesStatus status;
  final Subject? subject;
  final List<Note> notes;
  final String? errorMessage;
  final String? actionErrorMessage;
  final bool subjectDeleted;

  NotesState copyWith({
    NotesStatus? status,
    Subject? subject,
    List<Note>? notes,
    String? errorMessage,
    String? actionErrorMessage,
    bool? subjectDeleted,
  }) => NotesState(
    status: status ?? this.status,
    subject: subject ?? this.subject,
    notes: notes ?? this.notes,
    errorMessage: errorMessage,
    actionErrorMessage: actionErrorMessage,
    subjectDeleted: subjectDeleted ?? this.subjectDeleted,
  );

  @override
  List<Object?> get props => [
    status,
    subject,
    notes,
    errorMessage,
    actionErrorMessage,
    subjectDeleted,
  ];
}
