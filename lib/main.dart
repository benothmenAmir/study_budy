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
  await _activateAppCheck();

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

/// Web debug token, passed at run time only (never committed):
/// `flutter run -d chrome --dart-define=APP_CHECK_DEBUG_TOKEN=<token>`.
const _webDebugToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

/// Activates App Check. Never blocks startup: a failure is logged only.
/// Web has no reCAPTCHA key, so it uses the debug provider in debug builds
/// when a token is given, and skips App Check otherwise.
Future<void> _activateAppCheck() async {
  if (kIsWeb && (!kDebugMode || _webDebugToken.isEmpty)) return;
  try {
    await FirebaseAppCheck.instance.activate(
      providerWeb: kIsWeb ? WebDebugProvider(debugToken: _webDebugToken) : null,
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
