import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/ai_response_parser.dart';

import '../../../mocks/study_fixtures.dart';

void main() {
  final aiFailure = throwsA(isA<AiFailure>());

  group('summary', () {
    test('valid JSON → bullet points (bullet marks stripped)', () {
      expect(
        AiResponseParser.summary('{"bullets": ["- One", "• Two", "Three"]}'),
        ['One', 'Two', 'Three'],
      );
    });

    test('keeps at most 6 bullets', () {
      final raw = '{"bullets": [${List.filled(9, '"x"').join(',')}]}';
      expect(AiResponseParser.summary(raw), hasLength(6));
    });

    test('fewer than 3 bullets, wrong shape or not JSON → AiFailure', () {
      expect(() => AiResponseParser.summary('{"bullets": ["a"]}'), aiFailure);
      expect(() => AiResponseParser.summary('{"items": []}'), aiFailure);
      expect(() => AiResponseParser.summary('Sure! Here it is'), aiFailure);
      expect(() => AiResponseParser.summary('[]'), aiFailure);
    });
  });

  group('quiz', () {
    test('valid JSON → 5 QuizQuestions with 4 options', () {
      final quiz = AiResponseParser.quiz(quizJson());
      expect(quiz, hasLength(5));
      expect(quiz.first.options, hasLength(4));
      expect(quiz.first.correctIndex, 1);
      expect(quiz.first.explanation, 'Because 0.');
    });

    test('wrong count, wrong option count or bad index → AiFailure', () {
      expect(() => AiResponseParser.quiz(quizJson(count: 4)), aiFailure);
      expect(() => AiResponseParser.quiz(quizJson(options: 3)), aiFailure);
      expect(() => AiResponseParser.quiz(quizJson(correctIndex: 4)), aiFailure);
      expect(
        () => AiResponseParser.quiz(quizJson(correctIndex: -1)),
        aiFailure,
      );
    });

    test('invalid JSON → AiFailure (never a partial quiz)', () {
      expect(() => AiResponseParser.quiz('{"questions": [{"q'), aiFailure);
      expect(() => AiResponseParser.quiz(''), aiFailure);
      expect(
        () => AiResponseParser.quiz('{"questions": [1,2,3,4,5]}'),
        aiFailure,
      );
    });
  });

  group('flashcards', () {
    test('valid JSON → 8 cards', () {
      expect(AiResponseParser.flashcards(flashcardsJson()), hasLength(8));
    });

    test('backs longer than 30 words are cut', () {
      final cards = AiResponseParser.flashcards(
        flashcardsJson(back: List.filled(40, 'word').join(' ')),
      );
      expect(cards.first.back.split(' '), hasLength(30));
    });

    test('wrong count or invalid JSON → AiFailure', () {
      expect(
        () => AiResponseParser.flashcards(flashcardsJson(count: 7)),
        aiFailure,
      );
      expect(() => AiResponseParser.flashcards('nope'), aiFailure);
    });
  });
}
