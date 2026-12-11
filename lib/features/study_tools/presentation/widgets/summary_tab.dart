import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/ai_widgets.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/edited_label.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SummaryCubit>();
    final canGenerate = isLongEnoughForAi(note);
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) => switch (state.status) {
        SummaryStatus.idle => GeneratePrompt(
          icon: Icons.summarize_outlined,
          label: 'Generate summary',
          enabled: canGenerate,
          onGenerate: () => cubit.generate(note),
        ),
        SummaryStatus.loading => const AiLoadingView(
          message: 'Summarizing your note…',
        ),
        SummaryStatus.failure => AiErrorView(
          message:
              state.errorMessage ?? "AI couldn't generate this. Try again.",
          onRetry: () => cubit.generate(note),
        ),
        SummaryStatus.success => _SummaryResult(
          state: state,
          note: note,
          canRegenerate: canGenerate,
          onRegenerate: () => cubit.generate(note),
        ),
      },
    );
  }
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({
    required this.state,
    required this.note,
    required this.canRegenerate,
    required this.onRegenerate,
  });

  final SummaryState state;
  final Note note;
  final bool canRegenerate;
  final VoidCallback onRegenerate;

  /// AC5: the note was edited after the summary was made.
  bool get _isStale {
    final noteDate = note.updatedAt, summaryDate = state.summaryUpdatedAt;
    return noteDate != null &&
        summaryDate != null &&
        noteDate.isAfter(summaryDate);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_isStale)
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Your note changed since this summary'),
            ),
          ),
        for (final bullet in state.bullets)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  '),
                Expanded(child: Text(bullet, style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          editedLabel(
            state.summaryUpdatedAt,
            now: DateTime.now(),
          ).replaceFirst('Edited', 'Generated'),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: canRegenerate ? onRegenerate : null,
          icon: const Icon(Icons.refresh),
          label: const Text('Regenerate'),
        ),
      ],
    );
  }
}
