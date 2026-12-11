import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_out.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late SignOut useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignOut(repository);
  });

  test('delegates sign out to the repository', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await useCase();

    verify(() => repository.signOut()).called(1);
  });

  test('throws AuthFailure when sign out fails', () async {
    when(() => repository.signOut()).thenAnswer(
      (_) async => throw const AuthFailure('No connection. Try again.'),
    );

    expectLater(useCase(), throwsA(isA<AuthFailure>()));
  });
}
