import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

/// Manages AI flashcard deck generation, card flipping, and card navigation.
class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  /// Generates 8 flashcards from [note].
  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) {
        return;
      }
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) {
        return;
      }
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Toggles the current flashcard between front and back faces.
  void flipCard() {
    if (state.status != FlashcardsStatus.success || state.cards.isEmpty) {
      return;
    }
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        currentIndex: state.currentIndex,
        isFlipped: !state.isFlipped,
      ),
    );
  }

  /// Navigates to card [index] and resets it to the front face.
  void setIndex(int index) {
    if (state.status != FlashcardsStatus.success || state.cards.isEmpty) {
      return;
    }
    final clamped = index.clamp(0, state.cards.length - 1);
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        currentIndex: clamped,
        isFlipped: false,
      ),
    );
  }
}
