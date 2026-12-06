import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

/// Lifecycle status for the flashcards deck tab.
enum FlashcardsStatus { initial, loading, success, failure }

/// Immutable state emitted by `FlashcardsCubit`.
class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.initial,
    this.cards = const <Flashcard>[],
    this.currentIndex = 0,
    this.isFlipped = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int currentIndex;
  final bool isFlipped;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    status,
    cards,
    currentIndex,
    isFlipped,
    errorMessage,
  ];
}
