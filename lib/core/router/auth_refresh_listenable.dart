import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';

class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(WatchAuthState watchAuthState) {
    _subscription = watchAuthState().listen((_) => notifyListeners());
  }

  StreamSubscription<AppUser?>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
