import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';

enum NoteEditorStatus {
  /// A new note, ready to type.
  initial,

  /// Fetching an existing note: the form is locked.
  loading,

  /// The existing note is loaded into the form.
  ready,

  /// The note no longer exists ("This note was deleted").
  notFound,

  /// The existing note could not be loaded (Retry).
  loadFailure,
  saving,
  saved,
  deleted,

  /// Saving or deleting failed; the form keeps its text.
  error,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.title = '',
    this.content = '',
    this.initialTitle = '',
    this.initialContent = '',
    this.errorMessage,
    this.note,
  });

  final NoteEditorStatus status;

  /// Raw text as typed (not trimmed: trimming happens on save).
  final String title;
  final String content;

  /// Values the editor opened with, used to detect unsaved changes.
  final String initialTitle;
  final String initialContent;
  final String? errorMessage;

  /// The loaded note when editing; null for a new note.
  final Note? note;

  /// The form can be edited (a new note, or an existing one that loaded).
  bool get isEditable =>
      status == NoteEditorStatus.initial ||
      status == NoteEditorStatus.ready ||
      status == NoteEditorStatus.error;

  /// Save is enabled only for an editable form with a non-blank title and
  /// both fields within their limits.
  bool get canSave =>
      isEditable && NoteValidator.canSave(title: title, content: content);

  bool get isDirty => title != initialTitle || content != initialContent;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? title,
    String? content,
    String? initialTitle,
    String? initialContent,
    String? errorMessage,
    Note? note,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      title: title ?? this.title,
      content: content ?? this.content,
      initialTitle: initialTitle ?? this.initialTitle,
      initialContent: initialContent ?? this.initialContent,
      errorMessage: errorMessage,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [
    status,
    title,
    content,
    initialTitle,
    initialContent,
    errorMessage,
    note,
  ];
}
