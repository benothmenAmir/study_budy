import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/register_page.dart';

import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  testWidgets('shows field errors for invalid fields without submitting', (
    tester,
  ) async {
    final register = MockRegister();

    await tester.pumpWidget(
      MaterialApp(home: RegisterPage(cubit: RegisterCubit(register))),
    );
    await tester.enterText(find.byType(TextField).at(2), 'short');
    await tester.enterText(find.byType(TextField).at(3), 'different');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(
      find.text('Name must be between 2 and 40 characters'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
