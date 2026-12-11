import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

abstract interface class NotesRepository {
  /// Live list, sorted by `updatedAt` descending.
  Stream<List<Note>> watchNotes(String subjectId);

  /// Throws [NotFoundFailure] when the note no longer exists.
  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});

  /// Saves an AI summary (F3) with `summaryUpdatedAt`.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });
}
