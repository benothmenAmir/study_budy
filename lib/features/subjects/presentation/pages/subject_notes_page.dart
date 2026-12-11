import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.state.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/note_card.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/state_views.dart';

/// `/subjects/:subjectId`. Expects a [NotesCubit] already subscribed to
/// [subjectId].
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName,
    this.clock = DateTime.now,
  });

  final String subjectId;
  final String? subjectName;

  /// Injectable for tests of the "Edited …" label.
  final DateTime Function() clock;

  void _newNote(BuildContext context) =>
      context.push(AppRoutes.newNote(subjectId), extra: subjectName);

  void _openNote(BuildContext context, Note note) =>
      context.push(AppRoutes.note(subjectId, note.id), extra: subjectName);

  Future<void> _delete(BuildContext context, Note note) async {
    final cubit = context.read<NotesCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteNote(subjectId: subjectId, noteId: note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(subjectName ?? 'Notes')),
      body: BlocConsumer<NotesCubit, NotesState>(
        listenWhen: (_, current) => current.actionError != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.actionError!))),
        builder: (context, state) => switch (state.status) {
          NotesStatus.initial || NotesStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          NotesStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? 'Could not load your notes.',
            onRetry: () => context.read<NotesCubit>().subscribe(subjectId),
          ),
          NotesStatus.success when state.notes.isEmpty => EmptyStateView(
            icon: Icons.note_alt_outlined,
            message: 'No notes yet',
            actionLabel: 'New note',
            onAction: () => _newNote(context),
          ),
          NotesStatus.success => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: state.notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = state.notes[index];
              return NoteCard(
                note: note,
                now: clock(),
                onOpen: () => _openNote(context, note),
                onDelete: () => _delete(context, note),
              );
            },
          ),
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New note',
        onPressed: () => _newNote(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
