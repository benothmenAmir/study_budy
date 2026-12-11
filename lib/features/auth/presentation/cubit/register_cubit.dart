import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/register.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final fieldErrors = <String, String>{};
    final nameError = AuthValidator.validateName(name);
    if (nameError != null) fieldErrors['name'] = nameError;
    final emailError = AuthValidator.validateEmail(email);
    if (emailError != null) fieldErrors['email'] = emailError;
    final passwordError = AuthValidator.validatePassword(password);
    if (passwordError != null) fieldErrors['password'] = passwordError;
    final confirmError = AuthValidator.validateConfirmPassword(
      password,
      confirmPassword,
    );
    if (confirmError != null) fieldErrors['confirmPassword'] = confirmError;
    if (fieldErrors.isNotEmpty) {
      emit(RegisterState(fieldErrors: fieldErrors));
      return;
    }

    emit(const RegisterState(status: RegisterStatus.loading));
    try {
      final user = await _register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      emit(RegisterState(status: RegisterStatus.success, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
