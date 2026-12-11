import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/subject_validator.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) async {
    final error =
        SubjectValidator.validateName(name) ??
        SubjectValidator.validateColor(colorValue);
    if (error != null) throw ValidationFailure(error);
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
