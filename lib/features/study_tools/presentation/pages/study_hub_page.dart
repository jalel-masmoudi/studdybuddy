import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

/// Hub screen hosting Summary, Quiz, and Flashcards AI tools for one note.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StudyHubCubit>(
      create: (_) =>
          sl<StudyHubCubit>()..load(subjectId: subjectId, noteId: noteId),
      child: _StudyHubView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _StudyHubView extends StatelessWidget {
  const _StudyHubView({required this.subjectId, required this.noteId});

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyHubCubit, StudyHubState>(
      builder: (context, state) => switch (state.status) {
        StudyHubStatus.initial || StudyHubStatus.loading => Scaffold(
          appBar: AppBar(title: const Text('Study')),
          body: const Center(child: CircularProgressIndicator()),
        ),
        StudyHubStatus.failure => Scaffold(
          appBar: AppBar(title: const Text('Study')),
          body: StateFeedbackView(
            icon: Icons.cloud_off_rounded,
            title: state.errorMessage ?? 'Could not load note.',
            actionLabel: 'Retry',
            isError: true,
            onAction: () => context.read<StudyHubCubit>().load(
              subjectId: subjectId,
              noteId: noteId,
            ),
          ),
        ),
        StudyHubStatus.success =>
          state.note == null
              ? Scaffold(
                  appBar: AppBar(title: const Text('Study')),
                  body: const StateFeedbackView(
                    icon: Icons.note_outlined,
                    title: 'This note was deleted',
                  ),
                )
              : _StudyHubTabs(note: state.note!),
      },
    );
  }
}

class _StudyHubTabs extends StatelessWidget {
  const _StudyHubTabs({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SummaryCubit>(
          create: (_) => sl<SummaryCubit>()..seedNote(note),
        ),
        BlocProvider<QuizCubit>(create: (_) => sl<QuizCubit>()),
        BlocProvider<FlashcardsCubit>(create: (_) => sl<FlashcardsCubit>()),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(note.title),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Summary'),
                Tab(text: 'Quiz'),
                Tab(text: 'Flashcards'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              SummaryTab(note: note),
              QuizTab(note: note),
              FlashcardsTab(note: note),
            ],
          ),
        ),
      ),
    );
  }
}
