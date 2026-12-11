/// AI settings for F3 (docs/specs/ai-study-tools.md).
abstract final class AiConfig {
  /// Checked on https://firebase.google.com/docs/ai-logic/models on
  /// 2026-12-11: current stable general-use model for the Gemini Developer
  /// API. Change it here only (models get retired).
  static const String model = 'gemini-3.8-flash';

  /// Notes shorter than this can't use AI tools (AC2).
  static const int minNoteLength = 200;

  static const int summaryMinBullets = 3;
  static const int summaryMaxBullets = 6;
  static const int quizSize = 5;
  static const int quizOptions = 4;
  static const int flashcardCount = 8;
  static const int flashcardMaxWords = 30;
}
