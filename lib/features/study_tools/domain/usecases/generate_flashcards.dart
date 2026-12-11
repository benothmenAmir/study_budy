import 'package:study_budy_exam/features/study_tools/domain/entities/flashcard.dart';
import 'package:study_budy_exam/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

/// AC9: 8 cards; not stored in v1.
class GenerateFlashcards {
  const GenerateFlashcards(this._ai);

  final StudyAiRepository _ai;

  Future<List<Flashcard>> call(Note note) async {
    ensureLongEnoughForAi(note);
    return _ai.generateFlashcards(note);
  }
}
