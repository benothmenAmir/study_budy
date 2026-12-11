import 'dart:developer' as developer;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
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

  // App Check is enforced for Firebase AI Logic. Debug builds use the debug
  // provider: its token is printed in the device logs and must be registered
  // in the Firebase console (see docs/known-limitations.md). Release builds
  // use Play Integrity / DeviceCheck.
  // No web provider is configured, so App Check is skipped on web. A failed
  // activation is logged and never blocks startup.
  if (!kIsWeb) {
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode
            ? const AppleDebugProvider()
            : const AppleDeviceCheckProvider(),
      );
    } catch (error) {
      developer.log('App Check activation failed: $error', name: 'app_check');
    }
  }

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
