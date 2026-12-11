import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';

class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String displayName}) {
    final nameError = AuthValidator.validateName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.updateDisplayName(
      displayName: AuthValidator.normalizeName(displayName),
    );
  }
}
