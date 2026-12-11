import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/subject_validator.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) async {
    final error = SubjectValidator.validateName(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
