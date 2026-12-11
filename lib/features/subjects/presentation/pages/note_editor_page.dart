import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.state.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/state_views.dart';

/// `/subjects/:subjectId/notes/new` (noteId null) and
/// `/subjects/:subjectId/notes/:noteId` (edit).
class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({
    super.key,
    required this.subjectId,
    this.noteId,
    this.subjectName,
  });

  final String subjectId;
  final String? noteId;
  final String? subjectName;

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  // Created once. The cubit state is the source of truth for Save and unsaved
  // changes; the built-in maxLength counter shows each field's length.
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  bool get _isEditing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final cubit = context.read<NoteEditorCubit>();
    if (_isEditing) {
      cubit.load(subjectId: widget.subjectId, noteId: widget.noteId!);
    } else {
      cubit.start();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() => context.read<NoteEditorCubit>().saveNote(
    subjectId: widget.subjectId,
    noteId: widget.noteId,
  );

  Future<bool?> _confirm(String title, String body, String action) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(action == 'Discard' ? 'Keep editing' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDiscard() async {
    final discard = await _confirm(
      'Discard changes?',
      'You have unsaved changes.',
      'Discard',
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final cubit = context.read<NoteEditorCubit>();
    final confirmed = await _confirm(
      'Delete note?',
      'This note will be permanently deleted.',
      'Delete',
    );
    if (confirmed == true) {
      await cubit.deleteNote(
        subjectId: widget.subjectId,
        noteId: widget.noteId!,
      );
    }
  }

  void _onStateChanged(BuildContext context, NoteEditorState state) {
    switch (state.status) {
      case NoteEditorStatus.ready:
        // The existing note just loaded: fill the form once.
        _titleController.text = state.title;
        _contentController.text = state.content;
      case NoteEditorStatus.saved || NoteEditorStatus.deleted:
        Navigator.of(context).pop();
      case NoteEditorStatus.notFound:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? 'Note not found')),
        );
        Navigator.of(context).pop();
      case NoteEditorStatus.error when state.errorMessage != null:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        return PopScope(
          canPop: !state.isDirty || state.status == NoteEditorStatus.saved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscard();
          },
          child: Scaffold(
            appBar: AppBar(
              title: _EditorTitle(
                title: _isEditing ? 'Edit Note' : 'New Note',
                subjectName: widget.subjectName,
              ),
              actions: [
                if (_isEditing && state.note != null)
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _confirmDelete,
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _SaveButton(
                    isSaving: state.status == NoteEditorStatus.saving,
                    onPressed: state.canSave ? _save : null,
                  ),
                ),
              ],
            ),
            body: SafeArea(child: _body(state)),
          ),
        );
      },
    );
  }

  Widget _body(NoteEditorState state) {
    return switch (state.status) {
      NoteEditorStatus.loading || NoteEditorStatus.notFound => const Center(
        child: CircularProgressIndicator(),
      ),
      NoteEditorStatus.loadFailure => ErrorRetryView(
        message: state.errorMessage ?? 'Could not load this note.',
        onRetry: _load,
      ),
      _ => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('noteTitleField'),
              controller: _titleController,
              enabled: state.isEditable,
              maxLength: NoteValidator.maxTitleLength,
              textInputAction: TextInputAction.next,
              onChanged: context.read<NoteEditorCubit>().setTitle,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Note title',
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                key: const Key('noteContentField'),
                controller: _contentController,
                enabled: state.isEditable,
                maxLength: NoteValidator.maxContentLength,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline,
                onChanged: context.read<NoteEditorCubit>().setContent,
                decoration: const InputDecoration(
                  labelText: 'Note content',
                  hintText: 'Write or paste your lecture notes here...',
                  alignLabelWithHint: true,
                ),
              ),
            ),
            if (_isEditing && state.note != null) ...[
              const SizedBox(height: 16),
              _StudyTools(subjectId: widget.subjectId, noteId: widget.noteId!),
            ],
          ],
        ),
      ),
    };
  }
}

class _EditorTitle extends StatelessWidget {
  const _EditorTitle({required this.title, this.subjectName});

  final String title;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        if (subjectName != null && subjectName!.isNotEmpty)
          Text(
            subjectName!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Stitch "Study with Gemini AI": each button opens the study hub (F3) on its
/// tab (AC12).
class _StudyTools extends StatelessWidget {
  const _StudyTools({required this.subjectId, required this.noteId});

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget tool(String tab, IconData icon, String label) => Expanded(
      child: FilledButton.tonal(
        key: Key('study_$tab'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 64),
          backgroundColor: theme.colorScheme.secondaryContainer,
          foregroundColor: theme.colorScheme.onSecondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () =>
            context.push(AppRoutes.study(subjectId, noteId, tab: tab)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Icon(icon, size: 20), Text(label)],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, size: 18),
            const SizedBox(width: 4),
            Text('Study with Gemini AI', style: theme.textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            tool('summary', Icons.summarize_outlined, 'Summarize'),
            const SizedBox(width: 8),
            tool('quiz', Icons.quiz_outlined, 'Quiz me'),
            const SizedBox(width: 8),
            tool('flashcards', Icons.style_outlined, 'Flashcards'),
          ],
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.isSaving, required this.onPressed});

  final bool isSaving;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('noteSaveButton'),
      // The theme's full-width minimum size can't be used inside an AppBar.
      style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
      onPressed: isSaving ? null : onPressed,
      child: isSaving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    );
  }
}
