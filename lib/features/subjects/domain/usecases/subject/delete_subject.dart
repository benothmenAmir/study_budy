import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';

class DeleteSubject {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call(String subjectId) => _repository.deleteSubject(subjectId);
}
