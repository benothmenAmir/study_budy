import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:study_budy_exam/app.dart';
import 'package:study_budy_exam/core/di/injection.dart';
import 'package:study_budy_exam/core/router/app_router.dart';
import 'package:study_budy_exam/core/router/auth_refresh_listenable.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:study_budy_exam/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initDependencies();

  // Wait for Firebase to restore a persisted session so the first route is
  // decided with the real auth state (AC7: no flash of /login on restart).
  final watchAuthState = sl<WatchAuthState>();
  await watchAuthState().first;

  final authRepository = sl<AuthRepository>();
  final router = createAppRouter(
    isSignedIn: () => authRepository.currentUser != null,
    refreshListenable: AuthRefreshListenable(watchAuthState),
  );
  runApp(StudyBuddyApp(router: router));
}
