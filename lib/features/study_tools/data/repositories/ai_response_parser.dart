import 'dart:convert';

import 'package:study_budy_exam/core/ai/ai_config.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/flashcard.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/quiz_question.dart';

/// Parses and validates Gemini JSON. Pure Dart. Anything that doesn't match
/// the expected shape throws [AiFailure]: never a partial result (AC11).
abstract final class AiResponseParser {
  static const invalidMessage = "AI couldn't generate this. Try again.";

  static Never _invalid() => throw const AiFailure(invalidMessage);

  static Map<String, dynamic> _object(String raw) {
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      _invalid();
    }
    _invalid();
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty) _invalid();
    return value.trim();
  }

  static List<Object?> _list(Object? value) {
    if (value is! List) _invalid();
    return value;
  }

  /// `{"bullets": [..]}` → 3–6 bullet points (extra bullets are dropped).
  static List<String> summary(String raw) {
    final bullets = _list(_object(raw)['bullets'])
        .map(_text)
        .map((b) => b.replaceFirst(RegExp(r'^[-*•]\s*'), ''))
        .where((b) => b.isNotEmpty)
        .toList();
    if (bullets.length < AiConfig.summaryMinBullets) _invalid();
    return bullets.take(AiConfig.summaryMaxBullets).toList();
  }

  /// `{"questions": [..]}` → exactly 5 questions, 4 options, 0 ≤ index ≤ 3.
  static List<QuizQuestion> quiz(String raw) {
    final items = _list(_object(raw)['questions']);
    if (items.length != AiConfig.quizSize) _invalid();
    return items.map((item) {
      if (item is! Map<String, dynamic>) _invalid();
      final options = _list(item['options']).map(_text).toList();
      final correct = item['correctIndex'];
      if (options.length != AiConfig.quizOptions ||
          correct is! int ||
          correct < 0 ||
          correct >= AiConfig.quizOptions) {
        _invalid();
      }
      return QuizQuestion(
        question: _text(item['question']),
        options: options,
        correctIndex: correct,
        explanation: _text(item['explanation']),
      );
    }).toList();
  }

  /// `{"cards": [..]}` → exactly 8 cards; backs are cut to 30 words.
  static List<Flashcard> flashcards(String raw) {
    final items = _list(_object(raw)['cards']);
    if (items.length != AiConfig.flashcardCount) _invalid();
    return items.map((item) {
      if (item is! Map<String, dynamic>) _invalid();
      final words = _text(item['back']).split(RegExp(r'\s+'));
      final back = words.length <= AiConfig.flashcardMaxWords
          ? words.join(' ')
          : '${words.take(AiConfig.flashcardMaxWords).join(' ')}…';
      return Flashcard(front: _text(item['front']), back: back);
    }).toList();
  }
}
