import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/ai_widgets.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/flashcards_tab.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/quiz_tab.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

/// `/subjects/:subjectId/notes/:noteId/study` (AC1). Expects a loading
/// [StudyHubCubit] and one cubit per tab. Nothing is generated automatically.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
    this.initialTab = 'summary',
  });

  final String subjectId;
  final String noteId;
  final String initialTab;

  static const tabs = ['summary', 'quiz', 'flashcards'];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudyHubCubit, StudyHubState>(
      listenWhen: (previous, current) =>
          current.status == StudyHubStatus.ready &&
          previous.status != StudyHubStatus.ready,
      listener: (context, state) =>
          context.read<SummaryCubit>().showSaved(state.note!),
      builder: (context, state) => switch (state.status) {
        StudyHubStatus.loading => Scaffold(
          appBar: AppBar(title: const Text('Study')),
          body: const Center(child: CircularProgressIndicator()),
        ),
        StudyHubStatus.failure => Scaffold(
          appBar: AppBar(title: const Text('Study')),
          body: AiErrorView(
            message: state.errorMessage ?? 'Could not load this note.',
            onRetry: () => context.read<StudyHubCubit>().load(
              subjectId: subjectId,
              noteId: noteId,
            ),
          ),
        ),
        StudyHubStatus.ready => _Tabs(
          note: state.note!,
          initialIndex: tabs.indexOf(initialTab).clamp(0, tabs.length - 1),
        ),
      },
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.note, required this.initialIndex});

  final Note note;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: StudyHubPage.tabs.length,
      initialIndex: initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
    );
  }
}
