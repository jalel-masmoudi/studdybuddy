import 'package:equatable/equatable.dart';

import '../../../notes/domain/entities/note.dart';

/// Lifecycle status for loading the note into the Study Hub.
enum StudyHubStatus { initial, loading, success, failure }

/// Immutable state emitted by `StudyHubCubit`.
class StudyHubState extends Equatable {
  const StudyHubState({
    this.status = StudyHubStatus.initial,
    this.note,
    this.errorMessage,
  });

  final StudyHubStatus status;
  final Note? note;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, note, errorMessage];
}
