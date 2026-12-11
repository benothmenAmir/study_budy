import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';

/// Number of notes in a subject, shown in the delete confirmation (AC5).
class CountNotes {
  const CountNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) => _repository.countNotes(subjectId);
}
