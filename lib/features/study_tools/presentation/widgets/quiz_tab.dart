import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/quiz_question.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'ai_tool_prompt_view.dart';

/// Interactive 5-question multiple-choice quiz tab.
class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final isTooShort = note.content.trim().length < AiConfig.minNoteLength;

    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) => switch (state.status) {
        QuizStatus.initial => AiToolPromptView(
          icon: Icons.quiz_outlined,
          title: 'Test your recall',
          subtitle: 'Answer 5 multiple-choice questions built from this note.',
          buttonLabel: 'Generate quiz',
          isNoteTooShort: isTooShort,
          onGenerate: () => context.read<QuizCubit>().generate(note),
        ),
        QuizStatus.loading => const Center(child: CircularProgressIndicator()),
        QuizStatus.failure => StateFeedbackView(
          icon: Icons.error_outline_rounded,
          title: state.errorMessage ?? "AI couldn't generate this. Try again.",
          actionLabel: 'Retry',
          isError: true,
          onAction: () => context.read<QuizCubit>().generate(note),
        ),
        QuizStatus.inProgress => _QuizQuestionView(state: state),
        QuizStatus.completed => _QuizScoreView(
          state: state,
          note: note,
          isNoteTooShort: isTooShort,
        ),
      },
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;
    if (question == null) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final total = state.questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _QuizProgressHeader(
            currentIndex: state.currentIndex,
            total: total,
            score: state.score,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                question.question,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...List<Widget>.generate(
            question.options.length,
            (index) => _OptionTile(
              index: index,
              text: question.options[index],
              question: question,
              selectedIndex: state.selectedOptionIndex,
            ),
          ),
          if (state.hasAnsweredCurrent) ...[
            const SizedBox(height: 12),
            _ExplanationBanner(question: question, state: state),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<QuizCubit>().nextQuestion(),
              child: Text(
                state.currentIndex + 1 == total ? 'See score' : 'Next question',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.index,
    required this.text,
    required this.question,
    required this.selectedIndex,
  });

  final int index;
  final String text;
  final QuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final answered = selectedIndex != null;
    final isCorrect = index == question.correctIndex;
    final isSelected = index == selectedIndex;

    Color? background;
    Color borderColor = colors.outlineVariant;
    if (answered && isCorrect) {
      background = colors.secondaryContainer;
      borderColor = colors.secondary;
    } else if (answered && isSelected && !isCorrect) {
      background = colors.errorContainer;
      borderColor = colors.error;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answered
              ? null
              : () => context.read<QuizCubit>().selectOption(index),
          child: Padding(padding: const EdgeInsets.all(14), child: Text(text)),
        ),
      ),
    );
  }
}

class _ExplanationBanner extends StatelessWidget {
  const _ExplanationBanner({required this.question, required this.state});

  final QuizQuestion question;
  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRight = state.selectedOptionIndex == question.correctIndex;
    final container = isRight
        ? colors.secondaryContainer
        : colors.errorContainer;
    final foreground = isRight
        ? colors.onSecondaryContainer
        : colors.onErrorContainer;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRight ? 'Correct!' : 'Incorrect',
            style: TextStyle(fontWeight: FontWeight.w700, color: foreground),
          ),
          const SizedBox(height: 4),
          Text(question.explanation, style: TextStyle(color: foreground)),
        ],
      ),
    );
  }
}

class _QuizScoreView extends StatelessWidget {
  const _QuizScoreView({
    required this.state,
    required this.note,
    required this.isNoteTooShort,
  });

  final QuizState state;
  final Note note;
  final bool isNoteTooShort;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = state.questions.length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: colors.secondaryContainer,
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: 36,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Quiz complete',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${state.score} / $total',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => context.read<QuizCubit>().retrySameQuiz(),
                child: const Text('Retry same quiz'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: isNoteTooShort
                    ? null
                    : () => context.read<QuizCubit>().generate(note),
                child: const Text('New quiz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizProgressHeader extends StatelessWidget {
  const _QuizProgressHeader({
    required this.currentIndex,
    required this.total,
    required this.score,
  });

  final int currentIndex;
  final int total;
  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${currentIndex + 1} / $total',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text('Score: $score'),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (currentIndex + 1) / total),
      ],
    );
  }
}
