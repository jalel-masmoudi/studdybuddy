import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

/// Lifecycle status for the subjects list screen.
enum SubjectsStatus { initial, loading, success, failure }

/// Immutable state emitted by `SubjectsCubit`.
class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const <Subject>[],
    this.errorMessage,
    this.actionErrorMessage,
    this.isMutating = false,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;
  final String? errorMessage;
  final String? actionErrorMessage;
  final bool isMutating;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    String? errorMessage,
    String? actionErrorMessage,
    bool? isMutating,
  }) => SubjectsState(
    status: status ?? this.status,
    subjects: subjects ?? this.subjects,
    errorMessage: errorMessage,
    actionErrorMessage: actionErrorMessage,
    isMutating: isMutating ?? this.isMutating,
  );

  @override
  List<Object?> get props => [
    status,
    subjects,
    errorMessage,
    actionErrorMessage,
    isMutating,
  ];
}
