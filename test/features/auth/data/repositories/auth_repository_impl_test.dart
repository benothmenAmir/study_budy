import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/data/repositories/auth_repository_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

/// Rules that reject every write: used to simulate a failing profile write.
const _denyAllRules = '''
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if false;
    }
  }
}''';

void main() {
  late MockFirebaseAuth auth;
  late FakeFirebaseFirestore firestore;
  late MockUser user;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = FakeFirebaseFirestore();
    user = MockUser();
    repository = AuthRepositoryImpl(auth: auth, firestore: firestore);

    when(() => user.uid).thenReturn('uid-1');
    when(() => user.email).thenReturn('maya@uni.edu');
    when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => auth.signOut()).thenAnswer((_) async {});
  });

  void stubCreateUser() {
    final credential = MockUserCredential();
    when(() => credential.user).thenReturn(user);
    when(
      () => auth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);
  }

  group('register', () {
    test(
      'writes users/{uid} with displayName, email, createdAt (AC1)',
      () async {
        stubCreateUser();

        final result = await repository.register(
          name: 'Maya',
          email: 'maya@uni.edu',
          password: 'password1',
        );

        final doc = await firestore.doc('users/uid-1').get();
        expect(doc.exists, isTrue);
        expect(doc.data()!['displayName'], 'Maya');
        expect(doc.data()!['email'], 'maya@uni.edu');
        expect(doc.data()!['createdAt'], isA<Timestamp>());
        expect(result.id, 'uid-1');
        expect(result.displayName, 'Maya');
        verify(() => user.updateDisplayName('Maya')).called(1);
      },
    );

    test('maps email-already-in-use to "This email is already used" (AC2)', () {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      expect(
        repository.register(name: 'Maya', email: 'a@b.co', password: 'x'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'This email is already used',
          ),
        ),
      );
    });

    test('signs out and fails when the profile write keeps failing', () async {
      stubCreateUser();
      repository = AuthRepositoryImpl(
        auth: auth,
        firestore: FakeFirebaseFirestore(securityRules: _denyAllRules),
      );

      await expectLater(
        repository.register(name: 'Maya', email: 'a@b.co', password: 'x'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Could not create your profile. Please try again.',
          ),
        ),
      );
      verify(() => auth.signOut()).called(1);
    });
  });

  group('signIn', () {
    for (final code in [
      'wrong-password',
      'user-not-found',
      'invalid-credential',
    ]) {
      test('maps $code to "Wrong email or password" (AC5)', () {
        when(
          () => auth.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(FirebaseAuthException(code: code));

        expect(
          repository.signIn(email: 'a@b.co', password: 'x'),
          throwsA(
            isA<AuthFailure>().having(
              (f) => f.message,
              'message',
              'Wrong email or password',
            ),
          ),
        );
      });
    }

    test('maps network errors to NetworkFailure', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(
        repository.signIn(email: 'a@b.co', password: 'x'),
        throwsA(
          isA<NetworkFailure>().having(
            (f) => f.message,
            'message',
            'No connection. Try again.',
          ),
        ),
      );
    });

    test('maps too-many-requests to the wait message', () {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'too-many-requests'));

      expect(
        repository.signIn(email: 'a@b.co', password: 'x'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Too many attempts. Wait a moment.',
          ),
        ),
      );
    });
  });

  test('sendPasswordReset hides whether the account exists (AC9)', () async {
    when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
        .thenThrow(FirebaseAuthException(code: 'user-not-found'));

    await expectLater(
      repository.sendPasswordReset(email: 'nobody@b.co'),
      completes,
    );
  });

  test('updateDisplayName updates users/{uid} in Firestore (AC11)', () async {
    await firestore.doc('users/uid-1').set({
      'displayName': 'Maya',
      'email': 'maya@uni.edu',
    });
    when(() => auth.currentUser).thenReturn(user);

    final result = await repository.updateDisplayName(displayName: 'Maya L');

    final doc = await firestore.doc('users/uid-1').get();
    expect(doc.data()!['displayName'], 'Maya L');
    verify(() => user.updateDisplayName('Maya L')).called(1);
    expect(result.displayName, 'Maya L');
  });
}
