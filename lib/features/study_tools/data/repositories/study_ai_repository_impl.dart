import 'package:firebase_ai/firebase_ai.dart';

import 'package:study_budy_exam/core/ai/ai_config.dart';
import 'package:study_budy_exam/features/study_tools/data/datasources/gemini_client.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/ai_response_parser.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/flashcard.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/quiz_question.dart';
import 'package:study_budy_exam/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

const _languageRule =
    'Write in the same language as the note (for example French, Arabic or '
    'English). Use only information from the note.';

const _summaryPrompt =
    'Summarize this student note in ${AiConfig.summaryMinBullets} to '
    '${AiConfig.summaryMaxBullets} short bullet points. $_languageRule';

const _quizPrompt =
    'Create a multiple-choice quiz of exactly ${AiConfig.quizSize} questions '
    'about this student note. Each question has exactly '
    '${AiConfig.quizOptions} options and exactly one correct answer; '
    'correctIndex is its 0-based position. explanation is one sentence. '
    '$_languageRule';

const _flashcardsPrompt =
    'Create exactly ${AiConfig.flashcardCount} flashcards from this student '
    'note. front is a question or a term; back is the answer in at most '
    '${AiConfig.flashcardMaxWords} words. $_languageRule';

class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._client);

  final GeminiClient _client;

  static final summarySchema = Schema.object(
    properties: {'bullets': Schema.array(items: Schema.string())},
  );

  static final quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(items: Schema.string()),
            'correctIndex': Schema.integer(),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  /// AC12: only the note's title and content are sent to the model.
  static String promptFor(String instruction, Note note) =>
      '$instruction\n\nNote title: ${note.title}\n\nNote content:\n'
      '${note.content}';

  @override
  Future<List<String>> summarize(Note note) async => AiResponseParser.summary(
    await _client.generate(
      promptFor(_summaryPrompt, note),
      responseSchema: summarySchema,
    ),
  );

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async =>
      AiResponseParser.quiz(
        await _client.generate(
          promptFor(_quizPrompt, note),
          responseSchema: quizSchema,
        ),
      );

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async =>
      AiResponseParser.flashcards(
        await _client.generate(
          promptFor(_flashcardsPrompt, note),
          responseSchema: flashcardsSchema,
        ),
      );
}
