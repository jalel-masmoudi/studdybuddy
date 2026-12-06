import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../../../core/widgets/text_input_dialog.dart';
import '../../../subjects/domain/validators/subject_validators.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';

enum _SubjectMenuAction { rename, delete }

/// Screen displaying all notes inside a subject, sorted newest updated first.
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotesCubit>(
      create: (_) => sl<NotesCubit>()..load(subjectId),
      child: _SubjectNotesView(subjectId: subjectId),
    );
  }
}

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView({required this.subjectId});

  final String subjectId;

  Future<void> _handleMenuAction(
    BuildContext context,
    NotesState state,
    _SubjectMenuAction action,
  ) async {
    final cubit = context.read<NotesCubit>();
    final subjectName = state.subject?.name ?? 'this subject';
    if (action == _SubjectMenuAction.rename) {
      final newName = await showTextInputDialog(
        context,
        title: 'Rename subject',
        labelText: 'Subject name',
        confirmLabel: 'Save',
        initialValue: state.subject?.name ?? '',
        validator: SubjectValidators.validateName,
      );
      if (newName != null) {
        await cubit.renameSubject(subjectId, newName);
      }
      return;
    }

    final confirmed = await showConfirmationDialog(
      context,
      title: 'Delete subject?',
      message: 'Delete $subjectName and its ${state.notes.length} notes?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await cubit.deleteSubject(subjectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesCubit, NotesState>(
      listener: (context, state) {
        if (state.subjectDeleted) {
          context.go(AppRoutes.subjects);
          return;
        }
        if (state.actionErrorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.actionErrorMessage!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(state.subject?.name ?? 'Notes'),
            actions: [
              PopupMenuButton<_SubjectMenuAction>(
                onSelected: (action) =>
                    _handleMenuAction(context, state, action),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _SubjectMenuAction.rename,
                    child: Text('Rename subject'),
                  ),
                  PopupMenuItem(
                    value: _SubjectMenuAction.delete,
                    child: Text('Delete subject'),
                  ),
                ],
              ),
            ],
          ),
          body: _NotesBody(subjectId: subjectId, state: state),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push(AppRoutes.newNote(subjectId)),
            icon: const Icon(Icons.add),
            label: const Text('New note'),
          ),
        );
      },
    );
  }
}

class _NotesBody extends StatelessWidget {
  const _NotesBody({required this.subjectId, required this.state});

  final String subjectId;
  final NotesState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      NotesStatus.initial ||
      NotesStatus.loading => const Center(child: CircularProgressIndicator()),
      NotesStatus.failure => StateFeedbackView(
        icon: Icons.cloud_off_rounded,
        title: state.errorMessage ?? 'Could not load notes.',
        actionLabel: 'Retry',
        isError: true,
        onAction: () => context.read<NotesCubit>().load(subjectId),
      ),
      NotesStatus.success =>
        state.notes.isEmpty
            ? StateFeedbackView(
                icon: Icons.note_add_outlined,
                title: 'No notes yet',
                subtitle: 'Capture your lecture notes here to study with AI.',
                actionLabel: 'New note',
                onAction: () => context.push(AppRoutes.newNote(subjectId)),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.notes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final note = state.notes[index];
                  return NoteTile(
                    note: note,
                    onTap: () =>
                        context.push(AppRoutes.editNote(subjectId, note.id)),
                  );
                },
              ),
    };
  }
}
