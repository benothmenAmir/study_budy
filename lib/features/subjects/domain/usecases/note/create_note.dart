import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final error =
        NoteValidator.validateTitle(title) ??
        NoteValidator.validateContent(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.createNote(
      subjectId: subjectId,
      title: title.trim(),
      content: content,
    );
  }
}
