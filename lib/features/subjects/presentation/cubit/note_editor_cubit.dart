import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/create_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/update_note.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  /// Opens an empty form for a new note.
  void start({String title = '', String content = ''}) {
    emit(
      NoteEditorState(
        title: title,
        content: content,
        initialTitle: title,
        initialContent: content,
      ),
    );
  }

  /// Loads an existing note into the form. The form stays locked (and Save
  /// disabled) until this succeeds.
  Future<void> load({required String subjectId, required String noteId}) async {
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.ready,
          title: note.title,
          content: note.content,
          initialTitle: note.title,
          initialContent: note.content,
          note: note,
        ),
      );
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setContent(String content) => emit(state.copyWith(content: content));

  /// Creates the note when [noteId] is null, otherwise updates it.
  Future<void> saveNote({required String subjectId, String? noteId}) async {
    final isEdit = noteId != null;
    // Never write over an existing note whose content was not loaded.
    if (!state.isEditable || (isEdit && state.note == null)) return;

    final error =
        NoteValidator.validateTitle(state.title) ??
        NoteValidator.validateContent(state.content);
    if (error != null) {
      emit(state.copyWith(status: NoteEditorStatus.error, errorMessage: error));
      return;
    }

    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      if (isEdit) {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: state.title,
          content: state.content,
        );
      } else {
        await _createNote(
          subjectId: subjectId,
          title: state.title,
          content: state.content,
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.saved,
          initialTitle: state.title,
          initialContent: state.content,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.error,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.error,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
