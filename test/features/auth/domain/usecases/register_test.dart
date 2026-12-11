import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/register.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late Register useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = Register(repository);
  });

  test('creates the user with trimmed name and normalized email', () async {
    when(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => tUser);

    final result = await useCase(
      name: '  Maya Lin  ',
      email: '  MAYA.LIN@university.edu ',
      password: 'studybuddy2026',
      confirmPassword: 'studybuddy2026',
    );

    expect(result, tUser);
    verify(
      () => repository.register(
        name: 'Maya Lin',
        email: 'maya.lin@university.edu',
        password: 'studybuddy2026',
      ),
    ).called(1);
  });

  test('throws AuthFailure when the repository fails', () async {
    when(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => throw const AuthFailure('This email is already used'),
    );

    expectLater(
      useCase(
        name: 'Maya Lin',
        email: 'maya.lin@university.edu',
        password: 'studybuddy2026',
        confirmPassword: 'studybuddy2026',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('does not call the repository when confirmation mismatches', () {
    expect(
      () => useCase(
        name: 'Maya Lin',
        email: 'maya.lin@university.edu',
        password: 'studybuddy2026',
        confirmPassword: 'different123',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
