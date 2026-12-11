import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.errorMessage,
    this.actionError,
  });

  final NotesStatus status;
  final List<Note> notes;
  final String? errorMessage;
  final String? actionError;

  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? errorMessage,
    String? actionError,
  }) {
    return NotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      errorMessage: errorMessage,
      actionError: actionError,
    );
  }

  @override
  List<Object?> get props => [status, notes, errorMessage, actionError];
}
