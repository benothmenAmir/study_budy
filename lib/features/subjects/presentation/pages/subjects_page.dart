import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.state.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/state_views.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/subject_tile.dart';

/// `/subjects`. Expects a [SubjectsCubit] that is already subscribed.
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await SubjectFormSheet.show(context);
    if (result == null) return;
    await cubit.createSubject(name: result.name, colorValue: result.colorValue);
  }

  Future<void> _rename(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await SubjectFormSheet.show(
      context,
      initialName: subject.name,
      initialColor: subject.colorValue,
      isRename: true,
    );
    if (result == null || result.name == subject.name) return;
    await cubit.renameSubject(subjectId: subject.id, name: result.name);
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subject.id);
    if (count == null || !context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Delete ${subject.name} and its $count '
          '${count == 1 ? 'note' : 'notes'}?',
        ),
        content: const Text('This cannot be undone.'),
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
    if (confirmed == true) await cubit.deleteSubject(subject.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Subjects'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listenWhen: (_, current) => current.actionError != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.actionError!))),
        builder: (context, state) => switch (state.status) {
          SubjectsStatus.initial || SubjectsStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          SubjectsStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? 'Could not load your subjects.',
            onRetry: context.read<SubjectsCubit>().subscribe,
          ),
          SubjectsStatus.success when state.subjects.isEmpty => EmptyStateView(
            icon: Icons.folder_copy_outlined,
            message: 'No subjects yet',
            actionLabel: 'Create your first subject',
            onAction: () => _create(context),
          ),
          SubjectsStatus.success => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: state.subjects.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final subject = state.subjects[index];
              return SubjectTile(
                subject: subject,
                onTap: () => context.push(
                  AppRoutes.subjectNotes(subject.id),
                  extra: subject.name,
                ),
                onAction: (action) => switch (action) {
                  SubjectAction.rename => _rename(context, subject),
                  SubjectAction.delete => _delete(context, subject),
                },
              );
            },
          ),
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
    );
  }
}
