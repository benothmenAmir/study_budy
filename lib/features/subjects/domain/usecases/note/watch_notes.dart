import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';

class WatchNotes {
  const WatchNotes(this._repository);

  final NotesRepository _repository;

  Stream<List<Note>> call(String subjectId) =>
      _repository.watchNotes(subjectId);
}
