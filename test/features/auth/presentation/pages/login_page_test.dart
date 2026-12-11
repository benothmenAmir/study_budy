import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/login_page.dart';

import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  testWidgets(
    'shows a progress indicator and disables Sign in while signing in',
    (tester) async {
      final signIn = MockSignIn();
      final pending = Completer<AppUser?>();
      when(
        () => signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) => pending.future);

      await tester.pumpWidget(
        MaterialApp(home: LoginPage(cubit: LoginCubit(signIn))),
      );
      await tester.enterText(
        find.byType(TextField).at(0),
        'maya.lin@university.edu',
      );
      await tester.enterText(find.byType(TextField).at(1), 'studybuddy2026');
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    },
  );

  testWidgets('shows the sign-in error in a snackbar', (tester) async {
    final signIn = MockSignIn();
    when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => throw const AuthFailure('Wrong email or password'),
    );

    await tester.pumpWidget(
      MaterialApp(home: LoginPage(cubit: LoginCubit(signIn))),
    );
    await tester.enterText(
      find.byType(TextField).at(0),
      'maya.lin@university.edu',
    );
    await tester.enterText(find.byType(TextField).at(1), 'wrongpassword');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password'), findsOneWidget);
  });
}
