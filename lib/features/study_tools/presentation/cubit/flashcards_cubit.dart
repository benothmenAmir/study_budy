import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/flashcard.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

enum FlashcardsStatus { idle, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.idle,
    this.cards = const [],
    this.index = 0,
    this.showBack = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int index;

  /// The current card is flipped.
  final bool showBack;
  final String? errorMessage;

  /// AC10: "3 / 8".
  String get counter => '${index + 1} / ${cards.length}';

  @override
  List<Object?> get props => [status, cards, index, showBack, errorMessage];
}

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void flip() {
    if (state.status != FlashcardsStatus.success) return;
    emit(
      FlashcardsState(
        status: state.status,
        cards: state.cards,
        index: state.index,
        showBack: !state.showBack,
      ),
    );
  }

  /// Moves to [index] (clamped); the new card shows its front.
  void goTo(int index) {
    if (state.status != FlashcardsStatus.success) return;
    final target = index.clamp(0, state.cards.length - 1);
    if (target == state.index) return;
    emit(
      FlashcardsState(status: state.status, cards: state.cards, index: target),
    );
  }
}
