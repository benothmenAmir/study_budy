import 'package:study_budy_exam/features/study_tools/domain/entities/flashcard.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/quiz_question.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

/// AI study tools. Implementations send only the note's title and content
/// (AC12) and throw [AiFailure] on any failure or invalid output (AC11).
abstract interface class StudyAiRepository {
  /// 3–6 bullet points, in the note's language.
  Future<List<String>> summarize(Note note);

  /// Exactly 5 questions with 4 options and 1 correct answer each.
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Exactly 8 cards.
  Future<List<Flashcard>> generateFlashcards(Note note);
}
