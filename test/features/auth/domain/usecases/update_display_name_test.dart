import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/update_display_name.dart';

import '../../../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  test('updates the display name with a trimmed value', () async {
    final updated = tUser.copyWith(displayName: 'Maya L.');
    when(
      () =>
          repository.updateDisplayName(displayName: any(named: 'displayName')),
    ).thenAnswer((_) async => updated);

    final result = await useCase(displayName: '  Maya L. ');

    expect(result.displayName, 'Maya L.');
    verify(() => repository.updateDisplayName(displayName: 'Maya L.'))
        .called(1);
  });

  test('throws AuthFailure when the repository fails', () async {
    when(
      () =>
          repository.updateDisplayName(displayName: any(named: 'displayName')),
    ).thenAnswer(
      (_) async => throw const AuthFailure('No connection. Try again.'),
    );

    expectLater(useCase(displayName: 'Maya L.'), throwsA(isA<AuthFailure>()));
  });

  test('does not call the repository for an invalid name', () async {
    expect(() => useCase(displayName: 'M'), throwsA(isA<ValidationFailure>()));
    verifyNever(
      () =>
          repository.updateDisplayName(displayName: any(named: 'displayName')),
    );
  });
}
