import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/count_notes.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/create_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/delete_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/rename_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/watch_subjects.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountNotes _countNotes;

  StreamSubscription<List<Subject>>? _subscription;

  /// Starts (or restarts, for Retry) the live subjects stream.
  void subscribe() {
    _subscription?.cancel();
    emit(state.copyWith(status: SubjectsStatus.loading));
    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) return;
        emit(SubjectsState(status: SubjectsStatus.success, subjects: subjects));
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: _message(error),
          ),
        );
      },
    );
  }

  /// Returns true when the subject was created. The list updates through the
  /// live stream.
  Future<bool> createSubject({required String name, required int colorValue}) =>
      _run(() => _createSubject(name: name, colorValue: colorValue));

  Future<bool> renameSubject({
    required String subjectId,
    required String name,
  }) => _run(() => _renameSubject(subjectId: subjectId, name: name));

  Future<bool> deleteSubject(String subjectId) =>
      _run(() => _deleteSubject(subjectId));

  /// Number of notes for the delete confirmation, or null on error.
  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countNotes(subjectId);
    } on Failure catch (failure) {
      _emitActionError(failure.message);
      return null;
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Failure catch (failure) {
      _emitActionError(failure.message);
      return false;
    }
  }

  void _emitActionError(String message) {
    if (isClosed) return;
    emit(
      state.copyWith(actionError: message, errorMessage: state.errorMessage),
    );
    // Clear it so the same error can be shown again next time.
    emit(state.copyWith(errorMessage: state.errorMessage));
  }

  static String _message(Object error) =>
      error is Failure ? error.message : 'Something went wrong. Try again.';

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
