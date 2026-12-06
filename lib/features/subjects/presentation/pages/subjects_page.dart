import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../../core/widgets/text_input_dialog.dart';
import '../../domain/entities/subject.dart';
import '../../domain/validators/subject_validators.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/subject_form_sheet.dart';
import '../widgets/subject_tile.dart';

/// Home screen listing the student's subjects (`/subjects`).
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SubjectsCubit>(
      create: (_) => sl<SubjectsCubit>()..watch(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  Future<void> _openCreateSheet(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectFormSheet(
        onSubmit: (name, colorValue) =>
            cubit.createSubject(name: name, colorValue: colorValue),
      ),
    );
  }

  Future<void> _handleTileAction(
    BuildContext context,
    Subject subject,
    SubjectTileAction action,
  ) async {
    final cubit = context.read<SubjectsCubit>();
    if (action == SubjectTileAction.rename) {
      final nextName = await showTextInputDialog(
        context,
        title: 'Rename subject',
        labelText: 'Subject name',
        confirmLabel: 'Save',
        initialValue: subject.name,
        validator: SubjectValidators.validateName,
      );
      if (nextName != null) {
        await cubit.renameSubject(subjectId: subject.id, name: nextName);
      }
      return;
    }

    final noteCount = await cubit.countNotes(subject.id);
    if (noteCount == null || !context.mounted) {
      return;
    }
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Delete subject?',
      message: 'Delete ${subject.name} and its $noteCount notes?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await cubit.deleteSubject(subject.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.profile),
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listener: (context, state) {
          if (state.actionErrorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.actionErrorMessage!)),
              );
          }
        },
        builder: (context, state) => _SubjectsBody(
          state: state,
          onCreate: () => _openCreateSheet(context),
          onTileAction: (subject, action) =>
              _handleTileAction(context, subject, action),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
    );
  }
}

class _SubjectsBody extends StatelessWidget {
  const _SubjectsBody({
    required this.state,
    required this.onCreate,
    required this.onTileAction,
  });

  final SubjectsState state;
  final VoidCallback onCreate;
  final void Function(Subject subject, SubjectTileAction action) onTileAction;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      SubjectsStatus.initial || SubjectsStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      SubjectsStatus.failure => StateFeedbackView(
        icon: Icons.cloud_off_rounded,
        title: state.errorMessage ?? 'Could not load subjects.',
        actionLabel: 'Retry',
        isError: true,
        onAction: () => context.read<SubjectsCubit>().watch(),
      ),
      SubjectsStatus.success =>
        state.subjects.isEmpty
            ? StateFeedbackView(
                icon: Icons.menu_book_rounded,
                title: 'No subjects yet',
                subtitle: 'Organize your course notes by subject.',
                actionLabel: 'Create your first subject',
                onAction: onCreate,
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.subjects.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final subject = state.subjects[index];
                  return SubjectTile(
                    subject: subject,
                    onTap: () =>
                        context.push(AppRoutes.subjectNotes(subject.id)),
                    onAction: (action) => onTileAction(subject, action),
                  );
                },
              ),
    };
  }
}
