import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/summarize_note.dart';

import '../../../mocks/mock_notes_repository.dart';
import '../../../mocks/mock_study_ai_repository.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;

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

  test('generates the summary and saves it on the note', () async {
    when(() => ai.summarize(longNote)).thenAnswer((_) async => ['A', 'B', 'C']);

    final summary = await SummarizeNote(ai, notes)(longNote);

    expect(summary, 'A\nB\nC');
    verify(
      () => notes.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: 'A\nB\nC',
      ),
    ).called(1);
  });

  test('AiFailure: nothing is saved', () async {
    when(() => ai.summarize(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(
      SummarizeNote(ai, notes)(longNote),
      throwsA(isA<AiFailure>()),
    );
    verifyZeroInteractions(notes);
  });

  test('a short note is rejected without calling the AI', () async {
    await expectLater(
      SummarizeNote(ai, notes)(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(ai);
  });
}
