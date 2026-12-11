import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

/// A FirebaseAuth mock signed in as [uid] (or signed out when null).
MockFirebaseAuth signedInAuth(String? uid) {
  final auth = MockFirebaseAuth();
  if (uid == null) {
    when(() => auth.currentUser).thenReturn(null);
  } else {
    final user = MockUser();
    when(() => user.uid).thenReturn(uid);
    when(() => auth.currentUser).thenReturn(user);
  }
  return auth;
}
