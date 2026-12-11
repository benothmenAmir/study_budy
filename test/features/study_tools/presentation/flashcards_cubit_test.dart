import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/ai_response_parser.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/flashcards_cubit.dart';

import '../../../mocks/mock_study_ai_repository.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  late MockStudyAiRepository ai;
  final cards = AiResponseParser.flashcards(flashcardsJson());

  setUp(() => ai = MockStudyAiRepository());

  FlashcardsCubit build() => FlashcardsCubit(GenerateFlashcards(ai));

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate: [loading, success] with 8 cards',
    build: () {
      when(() => ai.generateFlashcards(longNote))
          .thenAnswer((_) async => cards);
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.success, cards: cards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate failure: [loading, failure]',
    build: () {
      when(() => ai.generateFlashcards(longNote))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return build();
    },
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      const FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  test('flip toggles; moving to a card shows its front; counter', () {
    final cubit = build()
      ..emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    expect(cubit.state.counter, '1 / 8');

    cubit.flip();
    expect(cubit.state.showBack, isTrue);

    cubit.goTo(2);
    expect(cubit.state.counter, '3 / 8');
    expect(cubit.state.showBack, isFalse);

    cubit.goTo(99);
    expect(cubit.state.index, 7);
  });

  test('a short note is rejected without calling the AI', () async {
    await expectLater(
      GenerateFlashcards(ai)(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(ai);
  });
}
