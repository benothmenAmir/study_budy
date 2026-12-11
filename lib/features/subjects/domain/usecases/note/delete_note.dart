import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';

class DeleteNote {
  const DeleteNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({required String subjectId, required String noteId}) =>
      _repository.deleteNote(subjectId: subjectId, noteId: noteId);
}
