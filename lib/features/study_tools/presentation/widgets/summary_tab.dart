import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/utils/short_date_format.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'ai_tool_prompt_view.dart';
import 'short_note_hint_banner.dart';

/// Summary tab displaying saved bullets, staleness banner, and regenerate CTA.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final isTooShort = note.content.trim().length < AiConfig.minNoteLength;

    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) => switch (state.status) {
        SummaryStatus.initial => AiToolPromptView(
          icon: Icons.summarize_outlined,
          title: 'Key takeaways in seconds',
          subtitle: 'Generate 3–6 focused bullet points from this note.',
          buttonLabel: 'Generate summary',
          isNoteTooShort: isTooShort,
          onGenerate: () => context.read<SummaryCubit>().generate(),
        ),
        SummaryStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        SummaryStatus.failure => StateFeedbackView(
          icon: Icons.error_outline_rounded,
          title: state.errorMessage ?? "AI couldn't generate this. Try again.",
          actionLabel: 'Retry',
          isError: true,
          onAction: () => context.read<SummaryCubit>().generate(),
        ),
        SummaryStatus.success => _SummaryContent(
          state: state,
          isNoteTooShort: isTooShort,
        ),
      },
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.state, required this.isNoteTooShort});

  final SummaryState state;
  final bool isNoteTooShort;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final activeNote = state.note;
    final summaryText = activeNote?.summary ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isSummaryOutdated) ...[
            const _OutdatedBanner(),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saved ${formatShortDate(activeNote?.summaryUpdatedAt)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    summaryText,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isNoteTooShort) ...[
            const ShortNoteHintBanner(),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: isNoteTooShort
                ? null
                : () => context.read<SummaryCubit>().generate(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Regenerate'),
          ),
        ],
      ),
    );
  }
}

class _OutdatedBanner extends StatelessWidget {
  const _OutdatedBanner();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: colors.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your note changed since this summary',
              style: TextStyle(
                color: colors.onTertiaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
