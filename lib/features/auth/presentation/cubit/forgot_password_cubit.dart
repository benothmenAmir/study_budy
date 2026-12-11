import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/send_password_reset.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  Future<void> sendLink({required String email}) async {
    emit(const ForgotPasswordState(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email: email);
      if (isClosed) return;
      emit(const ForgotPasswordState(status: ForgotPasswordStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
