import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/data/models/app_user_model.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this.auth, required this.firestore});

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  @override
  Stream<AppUser?> authStateChanges() {
    return auth.authStateChanges().map((user) => _toEntity(user));
  }

  @override
  AppUser? get currentUser => _toEntity(auth.currentUser);

  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toEntity(credential.user);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Could not create your account. Try again.');
      }

      final profile = AppUserModel(
        id: user.uid,
        email: email,
        displayName: name,
        createdAt: FieldValue.serverTimestamp(),
      );
      await _writeProfile(profile, retryOnce: true);
      // Keep the Auth profile in sync so currentUser / authStateChanges
      // expose the name (Profile page, AC10). Firestore stays the source of
      // truth, so a failure here must not fail the registration.
      try {
        await user.updateDisplayName(name);
      } catch (_) {
        // Best effort: the Firestore profile was written successfully.
      }

      return AppUser(id: user.uid, email: email, displayName: name);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await auth.signOut();
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found') return;
      throw _mapFailure(error);
    } catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<AppUser> updateDisplayName({required String displayName}) async {
    final user = auth.currentUser;
    if (user == null) {
      throw const AuthFailure('You need to sign in again.');
    }

    try {
      await firestore.collection('users').doc(user.uid).update({
        'displayName': displayName,
      });
      await user.updateDisplayName(displayName);
    } catch (error) {
      throw _mapFailure(error);
    }

    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: displayName,
    );
  }

  Future<void> _writeProfile(
    AppUserModel profile, {
    bool retryOnce = false,
  }) async {
    try {
      await firestore.collection('users').doc(profile.id).set(profile.toMap());
    } catch (error) {
      if (!retryOnce) rethrow;
      try {
        await firestore
            .collection('users')
            .doc(profile.id)
            .set(profile.toMap());
      } catch (_) {
        await auth.signOut();
        throw const AuthFailure(
          'Could not create your profile. Please try again.',
        );
      }
    }
  }

  AppUser? _toEntity(User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  Failure _mapFailure(Object error) {
    if (error is Failure) return error;
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'email-already-in-use' => const AuthFailure(
          'This email is already used',
        ),
        'wrong-password' ||
        'user-not-found' ||
        'invalid-credential' ||
        'invalid-login-credentials' => const AuthFailure(
          'Wrong email or password',
        ),
        'too-many-requests' => const AuthFailure(
          'Too many attempts. Wait a moment.',
        ),
        'network-request-failed' => const NetworkFailure(
          'No connection. Try again.',
        ),
        'weak-password' => const AuthFailure(
          'Password must be at least 8 characters',
        ),
        'user-disabled' => const AuthFailure('This account is disabled'),
        _ => AuthFailure(error.message ?? 'Something went wrong. Try again.'),
      };
    }
    if (error is FirebaseException) {
      if (error.code == 'network-error' || error.code == 'unavailable') {
        return const NetworkFailure('No connection. Try again.');
      }
      return const AuthFailure('Could not save your profile. Try again.');
    }
    return const AuthFailure('Something went wrong. Try again.');
  }
}
