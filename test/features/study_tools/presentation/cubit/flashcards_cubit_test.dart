import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

class _MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late _MockGenerateFlashcards generateFlashcards;

  setUp(() {
    generateFlashcards = _MockGenerateFlashcards();
  });

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Algorithms',
    content: 'A' * 220,
  );
  final cards = List<Flashcard>.generate(
    8,
    (index) => Flashcard(front: 'Front $index', back: 'Back $index'),
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, success] on success',
    build: () {
      when(() => generateFlashcards(note)).thenAnswer((_) async => cards);
      return FlashcardsCubit(generateFlashcards);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.success, cards: cards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] on AiFailure',
    build: () {
      when(() => generateFlashcards(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return FlashcardsCubit(generateFlashcards);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'flipCard toggles face and setIndex resets flip state',
    build: () => FlashcardsCubit(generateFlashcards),
    seed: () => FlashcardsState(status: FlashcardsStatus.success, cards: cards),
    act: (cubit) {
      cubit.flipCard();
      cubit.setIndex(2);
    },
    expect: () => [
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: cards,
        isFlipped: true,
      ),
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: cards,
        currentIndex: 2,
        isFlipped: false,
      ),
    ],
  );
}
