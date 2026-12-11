import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/ai_response_parser.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/quiz_cubit.dart';

import '../../../mocks/mock_study_ai_repository.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  late MockStudyAiRepository ai;
  // Correct answer is option 1 for every question.
  final questions = AiResponseParser.quiz(quizJson());

  setUp(() => ai = MockStudyAiRepository());

  QuizCubit build() => QuizCubit(GenerateQuiz(ai));

  blocTest<QuizCubit, QuizState>(
    'generate: [loading, inProgress]',
    build: () {
      when(() => ai.generateQuiz(longNote)).thenAnswer((_) async => questions);
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.inProgress, questions: questions),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'generate failure: [loading, failure]; no partial quiz',
    build: () {
      when(() => ai.generateQuiz(longNote))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      const QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  test('scoring: right and wrong answers, final score 3/5', () {
    final cubit = build()
      ..emit(QuizState(status: QuizStatus.inProgress, questions: questions));

    for (final option in [1, 0, 1, 2, 1]) {
      cubit.answer(option);
      expect(cubit.state.answeredCurrent, isTrue);
      cubit.next();
    }

    expect(cubit.state.status, QuizStatus.finished);
    expect(cubit.state.score, 3);
  });

  test('a second answer to the same question is ignored', () {
    final cubit = build()
      ..emit(QuizState(status: QuizStatus.inProgress, questions: questions));

    cubit
      ..answer(1)
      ..answer(0);

    expect(cubit.state.answers, [1]);
    expect(cubit.state.score, 1);
  });

  test('next before answering does nothing', () {
    final cubit = build()
      ..emit(QuizState(status: QuizStatus.inProgress, questions: questions));

    cubit.next();

    expect(cubit.state.index, 0);
  });

  test('retry restarts the same questions with a zero score', () {
    final cubit = build()
      ..emit(
        QuizState(
          status: QuizStatus.finished,
          questions: questions,
          index: 4,
          answers: const [1, 1, 1, 1, 1],
        ),
      );

    cubit.retry();

    expect(cubit.state.status, QuizStatus.inProgress);
    expect(cubit.state.questions, questions);
    expect(cubit.state.index, 0);
    expect(cubit.state.score, 0);
  });

  test('a short note is rejected without calling the AI', () async {
    await expectLater(
      GenerateQuiz(ai)(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(ai);
  });
}
