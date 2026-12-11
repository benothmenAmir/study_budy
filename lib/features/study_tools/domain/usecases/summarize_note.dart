import 'package:study_budy_exam/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';

/// Generates a summary and saves it on the note (AC3). Returns the saved text:
/// one bullet point per line.
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  Future<String> call(Note note) async {
    ensureLongEnoughForAi(note);
    final bullets = await _ai.summarize(note);
    final summary = bullets.join('\n');
    await _notes.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
