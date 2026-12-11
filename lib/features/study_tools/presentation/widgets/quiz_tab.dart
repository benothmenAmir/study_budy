import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/ai_widgets.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) => switch (state.status) {
        QuizStatus.idle => GeneratePrompt(
          icon: Icons.quiz_outlined,
          label: 'Generate quiz',
          enabled: isLongEnoughForAi(note),
          onGenerate: () => cubit.generate(note),
        ),
        QuizStatus.loading => const AiLoadingView(
          message: 'Writing your quiz…',
        ),
        QuizStatus.failure => AiErrorView(
          message:
              state.errorMessage ?? "AI couldn't generate this. Try again.",
          onRetry: () => cubit.generate(note),
        ),
        QuizStatus.inProgress => _QuestionView(state: state),
        QuizStatus.finished => _ScoreView(
          state: state,
          onRetry: cubit.retry,
          onNew: () => cubit.generate(note),
        ),
      },
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<QuizCubit>();
    final question = state.current;
    final chosen = state.currentAnswer;
    final total = state.questions.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${state.index + 1} / $total', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (state.index + 1) / total),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(question.question, style: theme.textTheme.titleMedium),
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: OutlinedButton(
              key: Key('quizOption$i'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                alignment: Alignment.centerLeft,
                backgroundColor: _optionColor(
                  theme,
                  i,
                  chosen,
                  question.correctIndex,
                ),
              ),
              onPressed: chosen == null ? () => cubit.answer(i) : null,
              child: Text(question.options[i]),
            ),
          ),
        if (chosen != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                chosen == question.correctIndex
                    ? Icons.check_circle
                    : Icons.cancel,
                color: chosen == question.correctIndex
                    ? Colors.green
                    : theme.colorScheme.error,
              ),
              const SizedBox(width: 8),
              Text(
                chosen == question.correctIndex ? 'Correct!' : 'Wrong',
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(question.explanation),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: cubit.next,
            child: Text(state.index == total - 1 ? 'See score' : 'Next'),
          ),
        ],
      ],
    );
  }

  static Color? _optionColor(ThemeData theme, int i, int? chosen, int correct) {
    if (chosen == null) return null;
    if (i == correct) return Colors.green.withValues(alpha: 0.18);
    if (i == chosen) return theme.colorScheme.error.withValues(alpha: 0.18);
    return null;
  }
}

class _ScoreView extends StatelessWidget {
  const _ScoreView({
    required this.state,
    required this.onRetry,
    required this.onNew,
  });

  final QuizState state;
  final VoidCallback onRetry;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              '${state.score}/${state.questions.length}',
              style: theme.textTheme.displaySmall,
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(220, 48)),
              onPressed: onRetry,
              child: const Text('Retry same quiz'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(220, 48)),
              onPressed: onNew,
              child: const Text('New quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
