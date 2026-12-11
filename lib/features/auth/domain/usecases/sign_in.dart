import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser?> call({required String email, required String password}) {
    final emailError = AuthValidator.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);
    final passwordError = AuthValidator.validateNotEmpty(password, 'password');
    if (passwordError != null) throw ValidationFailure(passwordError);

    return _repository.signIn(
      email: AuthValidator.normalizeEmail(email),
      password: password,
    );
  }
}
