import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/pages/study_hub_page.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';

import '../../../mocks/mock_notes_repository.dart';
import '../../../mocks/mock_study_ai_repository.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  late MockNotesRepository notes;
  late MockStudyAiRepository ai;

  setUp(() {
    notes = MockNotesRepository();
    ai = MockStudyAiRepository();
    when(
      () => notes.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<void> pumpHub(WidgetTester tester, Note note) async {
    when(() => notes.getNote(subjectId: note.subjectId, noteId: note.id))
        .thenAnswer((_) async => note);
    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  StudyHubCubit(GetNote(notes))
                    ..load(subjectId: note.subjectId, noteId: note.id),
            ),
            BlocProvider(create: (_) => SummaryCubit(SummarizeNote(ai, notes))),
          ],
          child: StudyHubPage(subjectId: note.subjectId, noteId: note.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('AC1: title, 3 tabs, nothing generated automatically', (
    tester,
  ) async {
    await pumpHub(tester, longNote);

    expect(find.text('Alkenes'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Quiz'), findsWidgets);
    expect(find.text('Flashcards'), findsWidgets);
    expect(find.text('Generate summary'), findsOneWidget);
    verifyZeroInteractions(ai);
  });

  testWidgets('AC2: a short note disables Generate with the hint', (
    tester,
  ) async {
    await pumpHub(tester, shortNote);

    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Generate summary'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
  });

  testWidgets('AC3: Generate shows the bullets and saves them', (tester) async {
    when(() => ai.summarize(longNote)).thenAnswer((_) async => ['A', 'B', 'C']);
    await pumpHub(tester, longNote);

    await tester.tap(find.text('Generate summary'));
    await tester.pumpAndSettle();

    expect(find.text('A'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
    verify(
      () => notes.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: 'A\nB\nC',
      ),
    ).called(1);
  });

  testWidgets('AC4/AC5: saved summary shows at once, with the changed banner', (
    tester,
  ) async {
    final note = Note(
      id: 'n1',
      subjectId: 's1',
      title: 'Alkenes',
      content: longNote.content,
      summary: 'Old point',
      summaryUpdatedAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 2, 1),
    );
    await pumpHub(tester, note);

    expect(find.text('Old point'), findsOneWidget);
    expect(find.text('Your note changed since this summary'), findsOneWidget);
    verifyZeroInteractions(ai);
  });

  testWidgets('AC11: an AI failure shows the message and Retry', (
    tester,
  ) async {
    when(() => ai.summarize(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
    await pumpHub(tester, longNote);

    await tester.tap(find.text('Generate summary'));
    await tester.pumpAndSettle();

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
