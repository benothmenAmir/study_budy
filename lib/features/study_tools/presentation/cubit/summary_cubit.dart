import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

enum SummaryStatus { idle, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.idle,
    this.summary,
    this.summaryUpdatedAt,
    this.errorMessage,
  });

  final SummaryStatus status;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final String? errorMessage;

  List<String> get bullets => (summary ?? '')
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  @override
  List<Object?> get props => [status, summary, summaryUpdatedAt, errorMessage];
}

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const SummaryState());

  final SummarizeNote _summarizeNote;
  final DateTime Function() _clock;

  /// AC4: a saved summary is shown immediately, nothing is generated.
  void showSaved(Note note) {
    final summary = note.summary;
    if (summary == null || summary.trim().isEmpty) return;
    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: summary,
        summaryUpdatedAt: note.summaryUpdatedAt,
      ),
    );
  }

  Future<void> generate(Note note) async {
    final previous = state;
    emit(
      SummaryState(
        status: SummaryStatus.loading,
        summary: previous.summary,
        summaryUpdatedAt: previous.summaryUpdatedAt,
      ),
    );
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: _clock(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
