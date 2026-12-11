import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/subjects_repository_impl.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';

import '../../../../mocks/mock_firebase_auth.dart';

const uid = 'uid-1';

/// Lets the not-awaited (queued) writes reach the fake database.
Future<void> flushWrites() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeFirebaseFirestore firestore;
  late SubjectsRepositoryImpl repository;

  CollectionReference<Map<String, dynamic>> subjects() =>
      firestore.collection('users').doc(uid).collection('subjects');

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = SubjectsRepositoryImpl(
      auth: signedInAuth(uid),
      firestore: firestore,
    );
  });

  group('watchSubjects', () {
    test('lists an old-format doc (colorValue "red", no updatedAt)', () async {
      // Same shape as the real document seen in the Firebase console.
      await subjects().doc('H4bl2RRnxtWslZ7iADyL').set({
        'colorValue': 'red',
        'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
        'id': 'H4bl2RRnxtWslZ7iADyL',
        'name': 'JAVA',
      });

      final list = await repository.watchSubjects().first;

      expect(list, hasLength(1));
      expect(list.single.id, 'H4bl2RRnxtWslZ7iADyL');
      expect(list.single.name, 'JAVA');
      expect(list.single.colorValue, SubjectPalette.red);
    });

    test('sorts by createdAt ascending (AC3)', () async {
      await subjects().doc('b').set({
        'name': 'Second',
        'colorValue': SubjectPalette.blue,
        'createdAt': Timestamp.fromDate(DateTime(2026, 2)),
      });
      await subjects().doc('a').set({
        'name': 'First',
        'colorValue': 'green',
        'createdAt': Timestamp.fromDate(DateTime(2026, 1)),
      });

      final list = await repository.watchSubjects().first;

      expect(list.map((s) => s.name), ['First', 'Second']);
    });

    test('skips a malformed doc instead of failing the whole list', () async {
      await subjects().doc('bad').set({'name': 12345, 'colorValue': 'red'});
      await subjects().doc('good').set({
        'name': 'JAVA',
        'colorValue': 'red',
        'createdAt': Timestamp.fromDate(DateTime(2026)),
      });

      final list = await repository.watchSubjects().first;

      expect(list.map((s) => s.id), ['good']);
    });

    test('emits new subjects live (AC2)', () async {
      final updates = repository.watchSubjects();
      final expectation = expectLater(
        updates,
        emitsInOrder([
          isEmpty,
          isA<List<Subject>>().having((l) => l.single.name, 'name', 'Maths'),
        ]),
      );

      await flushWrites();
      await repository.createSubject(
        name: 'Maths',
        colorValue: SubjectPalette.blue,
      );
      await expectation;
    });

    test('errors (never an empty list) when nobody is signed in', () {
      final signedOut = SubjectsRepositoryImpl(
        auth: signedInAuth(null),
        firestore: firestore,
      );

      expect(signedOut.watchSubjects(), emitsError(isA<AuthFailure>()));
    });
  });

  test('createSubject writes name, int color and createdAt', () async {
    await repository.createSubject(
      name: 'Maths',
      colorValue: SubjectPalette.blue,
    );
    await flushWrites();

    final docs = (await subjects().get()).docs;
    expect(docs, hasLength(1));
    expect(docs.single.data()['name'], 'Maths');
    expect(docs.single.data()['colorValue'], SubjectPalette.blue);
    expect(docs.single.data()['createdAt'], isA<Timestamp>());
  });

  test('renameSubject changes only the name (AC4)', () async {
    await subjects().doc('s1').set({
      'name': 'JAVA',
      'colorValue': 'red',
      'createdAt': Timestamp.fromDate(DateTime(2026)),
    });

    await repository.renameSubject(subjectId: 's1', name: 'Java 2');
    await flushWrites();

    final data = (await subjects().doc('s1').get()).data()!;
    expect(data['name'], 'Java 2');
    expect(data['colorValue'], 'red');
  });

  test('countNotes counts the subject notes (AC5)', () async {
    for (var i = 0; i < 3; i++) {
      await subjects().doc('s1').collection('notes').add({'title': 'n$i'});
    }

    expect(await repository.countNotes('s1'), 3);
    expect(await repository.countNotes('empty'), 0);
  });

  test('deleteSubject removes all notes then the subject (AC5)', () async {
    final subject = subjects().doc('s1');
    await subject.set({'name': 'JAVA', 'colorValue': 'red'});
    // More than one batch of 500.
    for (var i = 0; i < 501; i++) {
      await subject.collection('notes').doc('n$i').set({'title': 'n$i'});
    }
    await subjects().doc('other').set({'name': 'Keep', 'colorValue': 'blue'});

    await repository.deleteSubject('s1');
    await flushWrites();

    expect((await subject.get()).exists, isFalse);
    expect((await subject.collection('notes').get()).docs, isEmpty);
    expect((await subjects().doc('other').get()).exists, isTrue);
  });
}
