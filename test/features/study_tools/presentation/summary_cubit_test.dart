import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

import '../../../mocks/mock_notes_repository.dart';
import '../../../mocks/mock_study_ai_repository.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  final now = DateTime(2026, 12, 11);

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    when(
      () => notes.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    ).thenAnswer((_) async {});
  });

  SummaryCubit build() =>
      SummaryCubit(SummarizeNote(ai, notes), clock: () => now);

  blocTest<SummaryCubit, SummaryState>(
    'emits [loading, success]',
    build: () {
      when(() => ai.summarize(longNote))
          .thenAnswer((_) async => ['A', 'B', 'C']);
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading),
      SummaryState(
        status: SummaryStatus.success,
        summary: 'A\nB\nC',
        summaryUpdatedAt: now,
      ),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'emits [loading, failure] with the AI message',
    build: () {
      when(() => ai.summarize(longNote))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading),
      const SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'AC4: a saved summary is shown without generating',
    build: build,
    act: (cubit) => cubit.showSaved(
      Note(
        id: 'n1',
        subjectId: 's1',
        title: 'T',
        content: '',
        summary: 'A\nB',
        summaryUpdatedAt: now,
      ),
    ),
    expect: () => [
      SummaryState(
        status: SummaryStatus.success,
        summary: 'A\nB',
        summaryUpdatedAt: now,
      ),
    ],
    verify: (_) => verifyZeroInteractions(ai),
  );
}
