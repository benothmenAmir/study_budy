import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/forgot_password_page.dart';

import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  testWidgets('shows the generic sent message after Send link', (tester) async {
    final sendPasswordReset = MockSendPasswordReset();
    when(() => sendPasswordReset(email: any(named: 'email')))
        .thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordPage(cubit: ForgotPasswordCubit(sendPasswordReset)),
      ),
    );
    await tester.enterText(find.byType(TextField), 'maya.lin@university.edu');
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });
}
