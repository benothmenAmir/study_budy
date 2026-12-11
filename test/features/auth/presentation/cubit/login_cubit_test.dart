import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_state.dart';

import '../../../../mocks/mock_auth_repository.dart';
import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  late MockSignIn signIn;

  setUp(() {
    signIn = MockSignIn();
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign in succeeds',
    build: () {
      when(
        () => signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => tUser);
      return LoginCubit(signIn);
    },
    act: (cubit) => cubit.signIn(
      email: 'maya.lin@university.edu',
      password: 'studybuddy2026',
    ),
    expect: () => [
      const LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success, user: tUser),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] when sign in throws AuthFailure',
    build: () {
      when(
        () => signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => throw const AuthFailure('Wrong email or password'),
      );
      return LoginCubit(signIn);
    },
    act: (cubit) => cubit.signIn(
      email: 'maya.lin@university.edu',
      password: 'wrongpassword',
    ),
    expect: () => [
      const LoginState(status: LoginStatus.loading),
      const LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );
}
