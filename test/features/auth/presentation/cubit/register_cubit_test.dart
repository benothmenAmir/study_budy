import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_state.dart';

import '../../../../mocks/mock_auth_repository.dart';
import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  late MockRegister register;

  setUp(() {
    register = MockRegister();
  });

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when registration succeeds',
    build: () {
      when(
        () => register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      ).thenAnswer((_) async => tUser);
      return RegisterCubit(register);
    },
    act: (cubit) => cubit.register(
      name: 'Maya Lin',
      email: 'maya.lin@university.edu',
      password: 'studybuddy2026',
      confirmPassword: 'studybuddy2026',
    ),
    expect: () => [
      const RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success, user: tUser),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when registration throws AuthFailure',
    build: () {
      when(
        () => register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      ).thenAnswer(
        (_) async => throw const AuthFailure('This email is already used'),
      );
      return RegisterCubit(register);
    },
    act: (cubit) => cubit.register(
      name: 'Maya Lin',
      email: 'maya.lin@university.edu',
      password: 'studybuddy2026',
      confirmPassword: 'studybuddy2026',
    ),
    expect: () => [
      const RegisterState(status: RegisterStatus.loading),
      const RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits field errors without calling register for invalid fields',
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.register(
      name: 'M',
      email: 'bad-email',
      password: 'short',
      confirmPassword: 'different',
    ),
    expect: () => [
      RegisterState(
        fieldErrors: {
          'name': 'Name must be between 2 and 40 characters',
          'email': 'Enter a valid email address',
          'password': 'Password must be at least 8 characters',
          'confirmPassword': 'Passwords do not match',
        },
      ),
    ],
    verify: (_) {
      verifyNever(
        () => register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      );
    },
  );
}
