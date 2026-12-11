import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/forgot_password_state.dart';

import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() {
    sendPasswordReset = MockSendPasswordReset();
  });

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, success] when the reset email is sent',
    build: () {
      when(() => sendPasswordReset(email: any(named: 'email')))
          .thenAnswer((_) async {});
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendLink(email: 'maya.lin@university.edu'),
    expect: () => [
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
      const ForgotPasswordState(status: ForgotPasswordStatus.success),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when sending the reset email fails',
    build: () {
      when(() => sendPasswordReset(email: any(named: 'email'))).thenAnswer(
        (_) async => throw const NetworkFailure('No connection. Try again.'),
      );
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendLink(email: 'maya.lin@university.edu'),
    expect: () => [
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
      const ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
