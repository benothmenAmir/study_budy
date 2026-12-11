import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/widgets/ai_widgets.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FlashcardsCubit>();
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => switch (state.status) {
        FlashcardsStatus.idle => GeneratePrompt(
          icon: Icons.style_outlined,
          label: 'Generate flashcards',
          enabled: isLongEnoughForAi(note),
          onGenerate: () => cubit.generate(note),
        ),
        FlashcardsStatus.loading => const AiLoadingView(
          message: 'Making your flashcards…',
        ),
        FlashcardsStatus.failure => AiErrorView(
          message:
              state.errorMessage ?? "AI couldn't generate this. Try again.",
          onRetry: () => cubit.generate(note),
        ),
        FlashcardsStatus.success => const _Deck(),
      },
    );
  }
}

/// Swipe between cards (PageView), tap to flip, counter and prev/next.
class _Deck extends StatefulWidget {
  const _Deck();

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  // Purely visual scroll position; the card index lives in the cubit.
  late final PageController _pages = PageController(
    initialPage: context.read<FlashcardsCubit>().state.index,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) => _pages.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FlashcardsCubit>();
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) => Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: state.cards.length,
              onPageChanged: cubit.goTo,
              itemBuilder: (context, i) {
                final card = state.cards[i];
                final back = i == state.index && state.showBack;
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: _CardFace(
                    key: Key('flashcard$i'),
                    label: back ? 'Answer' : 'Question',
                    text: back ? card.back : card.front,
                    isBack: back,
                    onTap: cubit.flip,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Previous',
                  onPressed: state.index > 0
                      ? () => _go(state.index - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  state.counter,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton.filledTonal(
                  tooltip: 'Next',
                  onPressed: state.index < state.cards.length - 1
                      ? () => _go(state.index + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    super.key,
    required this.label,
    required this.text,
    required this.isBack,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool isBack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isBack
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: theme.textTheme.labelLarge),
              const SizedBox(height: 16),
              Text(
                text,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                'Tap to flip',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
