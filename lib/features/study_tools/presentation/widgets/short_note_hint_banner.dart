import 'package:flutter/material.dart';

import '../../../../core/ai/ai_config.dart';

/// Warning banner shown when note content is too short for AI generation.
class ShortNoteHintBanner extends StatelessWidget {
  const ShortNoteHintBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: colors.onTertiaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
