import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_in.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  test('returns the user and normalizes the email', () async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => tUser);

    final result = await useCase(
      email: '  MAYA.LIN@University.EDU  ',
      password: 'studybuddy2026',
    );

    expect(result, tUser);
    verify(
      () => repository.signIn(
        email: 'maya.lin@university.edu',
        password: 'studybuddy2026',
      ),
    ).called(1);
  });

  test('throws AuthFailure when credentials are rejected', () async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => throw const AuthFailure('Wrong email or password'),
    );

    expectLater(
      useCase(email: 'maya.lin@university.edu', password: 'wrongpassword'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('does not call the repository for an invalid email', () {
    expect(
      () => useCase(email: 'not-an-email', password: 'studybuddy2026'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
