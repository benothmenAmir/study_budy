import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late WatchAuthState useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = WatchAuthState(repository);
  });

  test('emits the signed-in user from the repository stream', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.value(tUser));

    expect(useCase(), emits(tUser));
  });

  test('emits a failure from the repository stream', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.error(const AuthFailure('stream failed')));

    expect(useCase(), emitsError(isA<AuthFailure>()));
  });
}
