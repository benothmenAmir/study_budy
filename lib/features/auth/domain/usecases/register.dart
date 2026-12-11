import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final nameError = AuthValidator.validateName(name);
    if (nameError != null) throw ValidationFailure(nameError);
    final emailError = AuthValidator.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);
    final passwordError = AuthValidator.validatePassword(password);
    if (passwordError != null) throw ValidationFailure(passwordError);
    final confirmError = AuthValidator.validateConfirmPassword(
      password,
      confirmPassword,
    );
    if (confirmError != null) throw ValidationFailure(confirmError);

    return _repository.register(
      name: AuthValidator.normalizeName(name),
      email: AuthValidator.normalizeEmail(email),
      password: password,
    );
  }
}
