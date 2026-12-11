import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_in.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> signIn({required String email, required String password}) async {
    emit(const LoginState(status: LoginStatus.loading));
    try {
      final user = await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.success, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        LoginState(status: LoginStatus.failure, errorMessage: failure.message),
      );
    }
  }
}
