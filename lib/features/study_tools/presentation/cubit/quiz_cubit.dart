import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/entities/quiz_question.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

enum QuizStatus { idle, loading, inProgress, finished, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.idle,
    this.questions = const [],
    this.index = 0,
    this.answers = const [],
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;

  /// Current question.
  final int index;

  /// Chosen option per answered question, in order.
  final List<int> answers;
  final String? errorMessage;

  QuizQuestion get current => questions[index];

  /// The current question has been answered (feedback is showing).
  bool get answeredCurrent => answers.length > index;

  int? get currentAnswer => answeredCurrent ? answers[index] : null;

  int get score {
    var total = 0;
    for (var i = 0; i < answers.length; i++) {
      if (answers[i] == questions[i].correctIndex) total++;
    }
    return total;
  }

  QuizState copyWith({
    QuizStatus? status,
    List<QuizQuestion>? questions,
    int? index,
    List<int>? answers,
  }) => QuizState(
    status: status ?? this.status,
    questions: questions ?? this.questions,
    index: index ?? this.index,
    answers: answers ?? this.answers,
  );

  @override
  List<Object?> get props => [status, questions, index, answers, errorMessage];
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  /// "Generate quiz" and "New quiz".
  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// AC7: one answer per question; a second tap is ignored.
  void answer(int option) {
    if (state.status != QuizStatus.inProgress || state.answeredCurrent) return;
    emit(state.copyWith(answers: [...state.answers, option]));
  }

  void next() {
    if (state.status != QuizStatus.inProgress || !state.answeredCurrent) return;
    final isLast = state.index == state.questions.length - 1;
    emit(
      isLast
          ? state.copyWith(status: QuizStatus.finished)
          : state.copyWith(index: state.index + 1),
    );
  }

  /// AC8: "Retry same quiz".
  void retry() {
    if (state.questions.isEmpty) return;
    emit(QuizState(status: QuizStatus.inProgress, questions: state.questions));
  }
}
