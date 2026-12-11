import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/send_password_reset.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('sends the reset link with a normalized email', () async {
    when(() => repository.sendPasswordReset(email: any(named: 'email')))
        .thenAnswer((_) async {});

    await useCase(email: '  MAYA.LIN@University.EDU  ');

    verify(() => repository.sendPasswordReset(email: 'maya.lin@university.edu'))
        .called(1);
  });

  test('throws AuthFailure when the repository fails', () async {
    when(() => repository.sendPasswordReset(email: any(named: 'email')))
        .thenAnswer(
          (_) async => throw const AuthFailure('No connection. Try again.'),
        );

    expectLater(
      useCase(email: 'maya.lin@university.edu'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('does not call the repository for an invalid email', () {
    expect(
      () => useCase(email: 'bad-email'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(email: any(named: 'email')));
  });
}
