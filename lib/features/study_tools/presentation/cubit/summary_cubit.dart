import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

/// Manages generating, displaying, and regenerating a note summary.
class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote) : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  /// Seeds the tab with the loaded [note] and immediately displays any saved summary.
  void seedNote(Note note) {
    final hasSavedSummary = (note.summary?.trim().isNotEmpty ?? false);
    emit(
      SummaryState(
        status: hasSavedSummary ? SummaryStatus.success : SummaryStatus.initial,
        note: note,
      ),
    );
  }

  /// Generates (or regenerates) and persists the summary for the active note.
  Future<void> generate() async {
    final currentNote = state.note;
    if (currentNote == null) {
      return;
    }
    emit(SummaryState(status: SummaryStatus.loading, note: currentNote));
    try {
      final summary = await _summarizeNote(currentNote);
      if (isClosed) {
        return;
      }
      final now = DateTime.now();
      final updatedAt = currentNote.updatedAt;
      final summaryUpdatedAt = updatedAt != null && !now.isAfter(updatedAt)
          ? updatedAt.add(const Duration(milliseconds: 1))
          : now;
      final updatedNote = Note(
        id: currentNote.id,
        subjectId: currentNote.subjectId,
        title: currentNote.title,
        content: currentNote.content,
        summary: summary,
        summaryUpdatedAt: summaryUpdatedAt,
        updatedAt: updatedAt,
      );
      emit(SummaryState(status: SummaryStatus.success, note: updatedNote));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          note: currentNote,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
