import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/notes_repository_impl.dart';

import '../../../../mocks/mock_firebase_auth.dart';

const uid = 'uid-1';

Future<void> flushWrites() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeFirebaseFirestore firestore;
  late NotesRepositoryImpl repository;

  /// The path the spec and architecture require.
  CollectionReference<Map<String, dynamic>> notes(String subjectId) => firestore
      .collection('users')
      .doc(uid)
      .collection('subjects')
      .doc(subjectId)
      .collection('notes');

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = NotesRepositoryImpl(
      auth: signedInAuth(uid),
      firestore: firestore,
    );
  });

  group('watchNotes', () {
    test('lists old-format notes, with or without updatedAt', () async {
      // Shape written by the old code: extra id / subjectId, no createdAt.
      await notes('s1').doc('old').set({
        'id': 'old',
        'subjectId': 's1',
        'title': 'Old note',
        'content': 'Body',
        'summary': null,
        'updatedAt': Timestamp.fromDate(DateTime(2026, 1)),
      });
      await notes('s1').doc('noDate').set({'title': 'No date', 'content': ''});

      final list = await repository.watchNotes('s1').first;

      expect(list.map((n) => n.id), containsAll(['old', 'noDate']));
    });

    test('sorts by updatedAt descending (AC6)', () async {
      await notes('s1').doc('a').set({
        'title': 'Older',
        'content': '',
        'updatedAt': Timestamp.fromDate(DateTime(2026, 1)),
      });
      await notes('s1').doc('b').set({
        'title': 'Newer',
        'content': '',
        'updatedAt': Timestamp.fromDate(DateTime(2026, 2)),
      });

      final list = await repository.watchNotes('s1').first;

      expect(list.map((n) => n.title), ['Newer', 'Older']);
    });

    test('skips a malformed note instead of failing the list', () async {
      await notes('s1').doc('bad').set({'title': 42});
      await notes('s1').doc('good').set({'title': 'Good', 'content': ''});

      final list = await repository.watchNotes('s1').first;

      expect(list.map((n) => n.id), ['good']);
    });
  });

  test('createNote writes to users/{uid}/subjects/{id}/notes', () async {
    await repository.createNote(
      subjectId: 's1',
      title: 'Intro',
      content: 'Body',
    );
    await flushWrites();

    final docs = (await notes('s1').get()).docs;
    expect(docs, hasLength(1));
    final data = docs.single.data();
    expect(data['title'], 'Intro');
    expect(data['content'], 'Body');
    expect(data['createdAt'], isA<Timestamp>());
    expect(data['updatedAt'], isA<Timestamp>());
  });

  test('getNote returns the stored note', () async {
    await notes('s1')
        .doc('n1')
        .set({'title': 'Intro', 'content': 'Body', 'summary': 'Short'});

    final note = await repository.getNote(subjectId: 's1', noteId: 'n1');

    expect(note.title, 'Intro');
    expect(note.content, 'Body');
    expect(note.summary, 'Short');
  });

  test('getNote on a deleted note throws "This note was deleted"', () {
    expect(
      repository.getNote(subjectId: 's1', noteId: 'gone'),
      throwsA(
        isA<NotFoundFailure>().having(
          (f) => f.message,
          'message',
          'This note was deleted',
        ),
      ),
    );
  });

  test(
    'updateNote changes title/content, sets updatedAt, keeps the summary',
    () async {
      await notes('s1').doc('n1').set({
        'title': 'Old',
        'content': 'Old body',
        'summary': 'Keep me',
        'createdAt': Timestamp.fromDate(DateTime(2025)),
      });

      await repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'New',
        content: 'New body',
      );
      await flushWrites();

      final data = (await notes('s1').doc('n1').get()).data()!;
      expect(data['title'], 'New');
      expect(data['content'], 'New body');
      expect(data['summary'], 'Keep me');
      expect(data['updatedAt'], isA<Timestamp>());
      expect(data['createdAt'], Timestamp.fromDate(DateTime(2025)));
    },
  );

  test('updateSummary saves summary and summaryUpdatedAt (F3 AC3)', () async {
    await notes('s1').doc('n1').set({'title': 'x', 'content': ''});

    await repository.updateSummary(
      subjectId: 's1',
      noteId: 'n1',
      summary: 'A\nB',
    );
    await flushWrites();

    final data = (await notes('s1').doc('n1').get()).data()!;
    expect(data['summary'], 'A\nB');
    expect(data['summaryUpdatedAt'], isA<Timestamp>());
    expect(data['title'], 'x');
  });

  test('deleteNote removes the note', () async {
    await notes('s1').doc('n1').set({'title': 'x', 'content': ''});

    await repository.deleteNote(subjectId: 's1', noteId: 'n1');
    await flushWrites();

    expect((await notes('s1').doc('n1').get()).exists, isFalse);
  });
}
