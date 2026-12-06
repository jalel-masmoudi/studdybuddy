import 'package:equatable/equatable.dart';

import '../../../notes/domain/entities/note.dart';

/// Lifecycle status for the AI summary tab.
enum SummaryStatus { initial, loading, success, failure }

/// Immutable state emitted by `SummaryCubit`.
class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.note,
    this.errorMessage,
  });

  final SummaryStatus status;
  final Note? note;
  final String? errorMessage;

  /// True when the note body/title was edited after the saved summary.
  bool get isSummaryOutdated {
    final currentNote = note;
    if (currentNote == null) {
      return false;
    }
    final updatedAt = currentNote.updatedAt;
    final summaryUpdatedAt = currentNote.summaryUpdatedAt;
    if (updatedAt == null || summaryUpdatedAt == null) {
      return false;
    }
    return updatedAt.isAfter(summaryUpdatedAt);
  }

  SummaryState copyWith({
    SummaryStatus? status,
    Note? note,
    String? errorMessage,
  }) => SummaryState(
    status: status ?? this.status,
    note: note ?? this.note,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, note, errorMessage];
}
