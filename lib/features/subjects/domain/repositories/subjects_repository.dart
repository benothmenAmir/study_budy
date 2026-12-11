import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';

abstract interface class SubjectsRepository {
  /// Live list, sorted by `createdAt` ascending.
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  /// Deletes the subject's notes (batches of up to 500), then the subject.
  Future<void> deleteSubject(String subjectId);

  Future<int> countNotes(String subjectId);
}
