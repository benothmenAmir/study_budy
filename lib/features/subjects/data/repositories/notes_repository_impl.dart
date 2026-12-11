import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/data/models/note_model.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/firestore_failures.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/notes_repository.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl({required this._auth, required this._firestore});

  static const deletedNoteMessage = 'This note was deleted';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw signedOutFailure;
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    try {
      return _notes(subjectId)
          .snapshots()
          .map((snapshot) {
            final notes = parseDocs(
              snapshot.docs,
              (doc) =>
                  NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
              source: 'NotesRepository',
            );
            // Newest first; a note still waiting for its server timestamp
            // was just edited, so it goes first.
            notes.sort((a, b) {
              final aDate = a.updatedAt, bDate = b.updatedAt;
              if (aDate == null && bDate == null) return 0;
              if (aDate == null) return -1;
              if (bDate == null) return 1;
              return bDate.compareTo(aDate);
            });
            return notes;
          })
          .handleError((Object error) => throw mapFirestoreError(error));
    } on Failure catch (failure) {
      return Stream.error(failure);
    }
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    final DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      doc = await _notes(subjectId).doc(noteId).get();
    } catch (error) {
      throw mapFirestoreError(error);
    }
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const NotFoundFailure(deletedNoteMessage);
    }
    return NoteModel.fromMap(doc.id, subjectId, data).toEntity();
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final doc = _notes(subjectId).doc();
    final model = NoteModel(
      id: doc.id,
      subjectId: subjectId,
      title: title,
      content: content,
    );
    queueWrite(doc.set(model.toCreateMap()));
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final model = NoteModel(
      id: noteId,
      subjectId: subjectId,
      title: title,
      content: content,
    );
    queueWrite(_notes(subjectId).doc(noteId).update(model.toUpdateMap()));
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    queueWrite(_notes(subjectId).doc(noteId).delete());
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    queueWrite(
      _notes(subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }
}
