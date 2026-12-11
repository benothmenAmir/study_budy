import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/repositories/subjects_repository.dart';

class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
