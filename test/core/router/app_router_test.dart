import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/core/router/app_router.dart';

void main() {
  group('authRedirect', () {
    test('sends a signed-out user on a protected route to /login (AC8)', () {
      for (final location in ['/subjects', '/profile', '/subjects/s1']) {
        expect(
          authRedirect(isSignedIn: false, location: location),
          AppRoutes.login,
        );
      }
    });

    test('lets a signed-out user open the public routes', () {
      for (final location in AppRoutes.public) {
        expect(authRedirect(isSignedIn: false, location: location), isNull);
      }
    });

    test('sends a signed-in user away from /login and /register (AC7)', () {
      expect(
        authRedirect(isSignedIn: true, location: AppRoutes.login),
        AppRoutes.subjects,
      );
      expect(
        authRedirect(isSignedIn: true, location: AppRoutes.register),
        AppRoutes.subjects,
      );
    });

    test('lets a signed-in user open protected routes', () {
      expect(
        authRedirect(isSignedIn: true, location: AppRoutes.subjects),
        isNull,
      );
      expect(
        authRedirect(isSignedIn: true, location: AppRoutes.profile),
        isNull,
      );
    });
  });
}
