import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';

class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({required String subjectId, required String noteId}) =>
      _repository.getNote(subjectId: subjectId, noteId: noteId);
}
