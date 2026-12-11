import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';

class UpdateNote {
  const UpdateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final error =
        NoteValidator.validateTitle(title) ??
        NoteValidator.validateContent(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.updateNote(
      subjectId: subjectId,
      noteId: noteId,
      title: title.trim(),
      content: content,
    );
  }
}
