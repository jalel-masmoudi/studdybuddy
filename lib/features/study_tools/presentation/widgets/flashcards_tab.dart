import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'ai_tool_prompt_view.dart';

/// Flashcards tab supporting swipe navigation, tap-to-flip, and prev/next buttons.
class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final isTooShort = note.content.trim().length < AiConfig.minNoteLength;

    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) => switch (state.status) {
        FlashcardsStatus.initial => AiToolPromptView(
          icon: Icons.style_outlined,
          title: 'Memorize key concepts',
          subtitle: 'Generate 8 active-recall flashcards from this note.',
          buttonLabel: 'Generate flashcards',
          isNoteTooShort: isTooShort,
          onGenerate: () => context.read<FlashcardsCubit>().generate(note),
        ),
        FlashcardsStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        FlashcardsStatus.failure => StateFeedbackView(
          icon: Icons.error_outline_rounded,
          title: state.errorMessage ?? "AI couldn't generate this. Try again.",
          actionLabel: 'Retry',
          isError: true,
          onAction: () => context.read<FlashcardsCubit>().generate(note),
        ),
        FlashcardsStatus.success => _FlashcardsDeckView(
          state: state,
          note: note,
          isNoteTooShort: isTooShort,
        ),
      },
    );
  }
}

class _FlashcardsDeckView extends StatefulWidget {
  const _FlashcardsDeckView({
    required this.state,
    required this.note,
    required this.isNoteTooShort,
  });

  final FlashcardsState state;
  final Note note;
  final bool isNoteTooShort;

  @override
  State<_FlashcardsDeckView> createState() => _FlashcardsDeckViewState();
}

class _FlashcardsDeckViewState extends State<_FlashcardsDeckView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.state.currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.state.cards;
    final current = widget.state.currentIndex;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${current + 1} / ${cards.length}',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: widget.isNoteTooShort
                    ? null
                    : () =>
                          context.read<FlashcardsCubit>().generate(widget.note),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Regenerate'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: cards.length,
              onPageChanged: (index) =>
                  context.read<FlashcardsCubit>().setIndex(index),
              itemBuilder: (context, index) => _FlipCard(
                card: cards[index],
                isFlipped: index == current && widget.state.isFlipped,
                onTap: () => context.read<FlashcardsCubit>().flipCard(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _DeckControls(
            current: current,
            total: cards.length,
            onPrevious: () => _animateTo(current - 1),
            onNext: () => _animateTo(current + 1),
          ),
        ],
      ),
    );
  }
}

class _DeckControls extends StatelessWidget {
  const _DeckControls({
    required this.current,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int current;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: current > 0 ? onPrevious : null,
            child: const Text('Previous'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: current + 1 < total ? onNext : null,
            child: const Text('Next'),
          ),
        ),
      ],
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.card,
    required this.isFlipped,
    required this.onTap,
  });

  final Flashcard card;
  final bool isFlipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Card(
        color: isFlipped
            ? colors.secondaryContainer
            : colors.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Column(
                key: ValueKey<bool>(isFlipped),
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isFlipped ? 'ANSWER' : 'QUESTION / TERM',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: isFlipped
                          ? colors.onSecondaryContainer
                          : colors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isFlipped ? card.back : card.front,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isFlipped
                          ? colors.onSecondaryContainer
                          : colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Tap card to flip',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
