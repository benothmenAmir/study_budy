import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    final emailError = AuthValidator.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);

    return _repository.sendPasswordReset(
      email: AuthValidator.normalizeEmail(email),
    );
  }
}
