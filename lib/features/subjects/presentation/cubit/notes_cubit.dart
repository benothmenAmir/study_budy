import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/watch_notes.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._watchNotes, this._deleteNote) : super(const NotesState());

  final WatchNotes _watchNotes;
  final DeleteNote _deleteNote;

  StreamSubscription<List<Note>>? _subscription;

  /// Starts (or restarts, for Retry) the live notes stream of a subject.
  void subscribe(String subjectId) {
    _subscription?.cancel();
    emit(state.copyWith(status: NotesStatus.loading));
    _subscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) return;
        emit(NotesState(status: NotesStatus.success, notes: notes));
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: NotesStatus.failure,
            errorMessage: error is Failure
                ? error.message
                : 'Something went wrong. Try again.',
          ),
        );
      },
    );
  }

  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(actionError: failure.message));
      emit(state.copyWith());
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
