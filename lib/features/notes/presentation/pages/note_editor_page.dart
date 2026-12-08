import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/state_feedback_view.dart';
import '../../domain/validators/note_validators.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';

/// Screen for creating or editing a note inside a subject.
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NoteEditorCubit>(
      create: (_) {
        final cubit = sl<NoteEditorCubit>();
        if (noteId == null) {
          cubit.initNew();
        } else {
          cubit.loadNote(subjectId: subjectId, noteId: noteId!);
        }
        return cubit;
      },
      child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  String _initialTitle = '';
  String _initialContent = '';
  String? _hydratedNoteId;
  bool _isHydrating = false;
  bool _isDirty = false;
  bool _didNavigateOut = false;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_updateDirtyFlag);
    _contentController.addListener(_updateDirtyFlag);
    _hydrateFromState(context.read<NoteEditorCubit>().state);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _updateDirtyFlag() {
    if (_isHydrating) {
      return;
    }
    final dirty =
        _titleController.text != _initialTitle ||
        _contentController.text != _initialContent;
    if (dirty != _isDirty) {
      setState(() => _isDirty = dirty);
    }
  }

  void _hydrateFromState(NoteEditorState state) {
    final note = state.note;
    if (note == null || _hydratedNoteId == note.id) {
      return;
    }
    _isHydrating = true;
    _hydratedNoteId = note.id;
    _initialTitle = note.title;
    _initialContent = note.content;
    _titleController.text = note.title;
    _contentController.text = note.content;
    _isDirty = false;
    _isHydrating = false;
  }

  void _leaveEditor() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.subjectNotes(widget.subjectId));
    }
  }

  void _handleStateChanged(BuildContext context, NoteEditorState state) {
    _hydrateFromState(state);
    if (state.actionErrorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.actionErrorMessage!)));
    }
    if (_didNavigateOut) {
      return;
    }
    if (state.status == NoteEditorStatus.notFound) {
      _didNavigateOut = true;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? 'This note was deleted'),
          ),
        );
      _leaveEditor();
    } else if (state.status == NoteEditorStatus.saved ||
        state.status == NoteEditorStatus.deleted) {
      _didNavigateOut = true;
      _leaveEditor();
    }
  }

  Future<void> _confirmDiscardAndPop() async {
    final discard = await showConfirmationDialog(
      context,
      title: 'Discard changes?',
      message: 'Your unsaved edits will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      isDestructive: true,
    );
    if (discard && mounted) {
      setState(() => _isDirty = false);
      _leaveEditor();
    }
  }

  Future<void> _confirmDelete() async {
    final noteId = widget.noteId;
    if (noteId == null) {
      return;
    }
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Delete note?',
      message: 'This note and its saved summary will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      await context.read<NoteEditorCubit>().deleteNote(
        subjectId: widget.subjectId,
        noteId: noteId,
      );
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<NoteEditorCubit>().saveNote(
      subjectId: widget.subjectId,
      noteId: widget.noteId,
      title: _titleController.text,
      content: _contentController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: _handleStateChanged,
      builder: (context, state) {
        final isSaving = state.status == NoteEditorStatus.saving;
        final canPopNow =
            !_isDirty ||
            state.status == NoteEditorStatus.saved ||
            state.status == NoteEditorStatus.deleted;

        return PopScope(
          canPop: canPopNow,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isDirty) {
              _confirmDiscardAndPop();
            }
          },
          child: Scaffold(
            appBar: _buildAppBar(context, state, isSaving),
            body: _buildBody(context, state, isSaving),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    NoteEditorState state,
    bool isSaving,
  ) {
    final isEdit = widget.noteId != null;
    final canAct = isEdit && !isSaving && state.note != null;
    return AppBar(
      title: Text(isEdit ? 'Edit note' : 'New note'),
      actions: [
        if (isEdit)
          TextButton.icon(
            onPressed: canAct
                ? () => context.push(
                    AppRoutes.studyHub(widget.subjectId, widget.noteId!),
                  )
                : null,
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Study'),
          ),
        if (isEdit)
          IconButton(
            onPressed: canAct ? _confirmDelete : null,
            tooltip: 'Delete note',
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoteEditorState state,
    bool isSaving,
  ) {
    if (state.status == NoteEditorStatus.initial ||
        state.status == NoteEditorStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == NoteEditorStatus.failure) {
      return StateFeedbackView(
        icon: Icons.cloud_off_rounded,
        title: state.errorMessage ?? 'Could not load note.',
        actionLabel: 'Retry',
        isError: true,
        onAction: widget.noteId == null
            ? null
            : () => context.read<NoteEditorCubit>().loadNote(
                subjectId: widget.subjectId,
                noteId: widget.noteId!,
              ),
      );
    }

    return _NoteEditorForm(
      formKey: _formKey,
      titleController: _titleController,
      contentController: _contentController,
      isSaving: isSaving,
      onSave: _save,
    );
  }
}

class _NoteEditorForm extends StatelessWidget {
  const _NoteEditorForm({
    required this.formKey,
    required this.titleController,
    required this.contentController,
    required this.isSaving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: titleController,
              enabled: !isSaving,
              validator: NoteValidators.validateTitle,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: TextFormField(
                controller: contentController,
                enabled: !isSaving,
                validator: NoteValidators.validateContent,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Note content',
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: contentController,
              builder: (_, value, _) => Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${value.text.length} / ${NoteValidators.maxContentLength}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: isSaving ? null : onSave,
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
