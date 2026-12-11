import 'package:study_budy_exam/features/study_tools/domain/entities/quiz_question.dart';
import 'package:study_budy_exam/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

/// AC6: 5 questions; not stored in v1.
class GenerateQuiz {
  const GenerateQuiz(this._ai);

  final StudyAiRepository _ai;

  Future<List<QuizQuestion>> call(Note note) async {
    ensureLongEnoughForAi(note);
    return _ai.generateQuiz(note);
  }
}
