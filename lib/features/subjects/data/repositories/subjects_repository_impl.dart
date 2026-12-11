import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/data/models/subject_model.dart';
import 'package:study_budy_exam/features/subjects/data/repositories/firestore_failures.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl({required this._auth, required this._firestore});

  /// Firestore allows at most 500 writes per batch.
  static const int batchLimit = 500;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _subjects() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw signedOutFailure;
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    try {
      return _subjects()
          .snapshots()
          .map((snapshot) {
            final subjects = parseDocs(
              snapshot.docs,
              (doc) => SubjectModel.fromMap(doc.id, doc.data()).toEntity(),
              source: 'SubjectsRepository',
            );
            // Oldest first; a subject still waiting for its server
            // timestamp is the newest, so it goes last.
            subjects.sort((a, b) {
              final aDate = a.createdAt, bDate = b.createdAt;
              if (aDate == null && bDate == null) return 0;
              if (aDate == null) return 1;
              if (bDate == null) return -1;
              return aDate.compareTo(bDate);
            });
            return subjects;
          })
          .handleError((Object error) => throw mapFirestoreError(error));
    } on Failure catch (failure) {
      return Stream.error(failure);
    }
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final doc = _subjects().doc();
    final model = SubjectModel(id: doc.id, name: name, colorValue: colorValue);
    queueWrite(doc.set(model.toMap()));
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    queueWrite(_subjects().doc(subjectId).update({'name': name}));
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final subject = _subjects().doc(subjectId);
    final QuerySnapshot<Map<String, dynamic>> notes;
    try {
      notes = await subject.collection('notes').get();
    } catch (error) {
      throw mapFirestoreError(error);
    }
    // The client SDK does not cascade: delete the notes in batches of up to
    // 500, then the subject. Firestore applies queued writes in order.
    final docs = notes.docs;
    for (var start = 0; start < docs.length; start += batchLimit) {
      final batch = _firestore.batch();
      final end = (start + batchLimit).clamp(0, docs.length);
      for (final doc in docs.sublist(start, end)) {
        batch.delete(doc.reference);
      }
      queueWrite(batch.commit());
    }
    queueWrite(subject.delete());
  }

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      final notes = await _subjects().doc(subjectId).collection('notes').get();
      return notes.size;
    } catch (error) {
      throw mapFirestoreError(error);
    }
  }
}
