import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/login_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/register_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/login_page.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/profile_page.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/register_page.dart';

import '../../../../mocks/mock_auth_repository.dart';
import '../../../../mocks/mock_auth_usecases.dart';

/// Pumps [page] at [start] inside a real GoRouter whose other routes are
/// simple markers, so navigation can be asserted.
Future<GoRouter> pumpWithRouter(
  WidgetTester tester, {
  required String start,
  required Widget page,
}) async {
  Widget marker(String name) => Scaffold(body: Text('route:$name'));
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => start == AppRoutes.login ? page : marker('login'),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) =>
            start == AppRoutes.register ? page : marker('register'),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, _) =>
            start == AppRoutes.profile ? page : marker('profile'),
      ),
      GoRoute(path: AppRoutes.subjects, builder: (_, _) => marker('subjects')),
    ],
  );
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('AC4: a successful sign in lands on /subjects', (tester) async {
    final signIn = MockSignIn();
    when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => tUser);

    await pumpWithRouter(
      tester,
      start: AppRoutes.login,
      page: LoginPage(cubit: LoginCubit(signIn)),
    );
    await tester.enterText(find.byType(TextField).at(0), 'maya@uni.edu');
    await tester.enterText(find.byType(TextField).at(1), 'password1');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('route:subjects'), findsOneWidget);
  });

  testWidgets('AC1: a successful registration lands on /subjects', (
    tester,
  ) async {
    final register = MockRegister();
    when(
      () => register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ).thenAnswer((_) async => tUser);

    await pumpWithRouter(
      tester,
      start: AppRoutes.register,
      page: RegisterPage(cubit: RegisterCubit(register)),
    );
    await tester.enterText(find.byType(TextField).at(0), 'Maya');
    await tester.enterText(find.byType(TextField).at(1), 'maya@uni.edu');
    await tester.enterText(find.byType(TextField).at(2), 'password1');
    await tester.enterText(find.byType(TextField).at(3), 'password1');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('route:subjects'), findsOneWidget);
  });

  testWidgets('AC2: an email in use shows the message and stays on register', (
    tester,
  ) async {
    final register = MockRegister();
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

    await pumpWithRouter(
      tester,
      start: AppRoutes.register,
      page: RegisterPage(cubit: RegisterCubit(register)),
    );
    await tester.enterText(find.byType(TextField).at(0), 'Maya');
    await tester.enterText(find.byType(TextField).at(1), 'maya@uni.edu');
    await tester.enterText(find.byType(TextField).at(2), 'password1');
    await tester.enterText(find.byType(TextField).at(3), 'password1');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('This email is already used'), findsOneWidget);
    expect(find.byType(RegisterPage), findsOneWidget);
  });

  group('Profile', () {
    late MockWatchAuthState watchAuthState;
    late MockSignOut signOut;

    setUp(() {
      watchAuthState = MockWatchAuthState();
      signOut = MockSignOut();
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(tUser));
    });

    testWidgets('AC10: shows the display name and a read-only email', (
      tester,
    ) async {
      await pumpWithRouter(
        tester,
        start: AppRoutes.profile,
        page: ProfilePage(
          cubit: ProfileCubit(watchAuthState, MockUpdateDisplayName(), signOut),
        ),
      );

      expect(find.text(tUser.email), findsOneWidget);
      // The only editable field is the display name.
      expect(find.byType(TextField), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, tUser.displayName);
    });

    testWidgets('AC12: Sign out lands on /login with nothing to go back to', (
      tester,
    ) async {
      when(() => signOut()).thenAnswer((_) async {});
      final router = await pumpWithRouter(
        tester,
        start: AppRoutes.profile,
        page: ProfilePage(
          cubit: ProfileCubit(watchAuthState, MockUpdateDisplayName(), signOut),
        ),
      );

      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(find.text('route:login'), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  });
}
