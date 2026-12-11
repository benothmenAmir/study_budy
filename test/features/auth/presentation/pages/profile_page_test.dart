import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/profile_page.dart';

import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  late MockWatchAuthState watchAuthState;
  late ProfileCubit cubit;

  setUp(() {
    watchAuthState = MockWatchAuthState();
    cubit = ProfileCubit(
      watchAuthState,
      MockUpdateDisplayName(),
      MockSignOut(),
    );
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(() => watchAuthState()).thenAnswer(
      (_) => Stream<AppUser?>.fromFuture(Completer<AppUser?>().future),
    );

    await tester.pumpWidget(MaterialApp(home: ProfilePage(cubit: cubit)));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an error with a retry button when loading fails', (
    tester,
  ) async {
    when(() => watchAuthState()).thenAnswer((_) => Stream.value(null));

    await tester.pumpWidget(MaterialApp(home: ProfilePage(cubit: cubit)));
    await tester.pumpAndSettle();

    expect(find.text('You need to sign in again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
