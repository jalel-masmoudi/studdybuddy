import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

/// Loads the target note for the Study Hub without triggering any AI calls.
class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this._getNote) : super(const StudyHubState());

  final GetNote _getNote;

  /// Fetches the note identified by [subjectId] and [noteId].
  Future<void> load({required String subjectId, required String noteId}) async {
    emit(const StudyHubState(status: StudyHubStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) {
        return;
      }
      emit(StudyHubState(status: StudyHubStatus.success, note: note));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
