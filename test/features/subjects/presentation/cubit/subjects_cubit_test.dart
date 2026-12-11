import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/count_notes.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/create_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/delete_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/rename_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/watch_subjects.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.state.dart';

import '../../../../mocks/mock_subjects_repository.dart';

void main() {
  late MockSubjectsRepository repository;
  const java = Subject(id: 's1', name: 'JAVA', colorValue: SubjectPalette.red);

  setUp(() => repository = MockSubjectsRepository());

  SubjectsCubit buildCubit() => SubjectsCubit(
    WatchSubjects(repository),
    CreateSubject(repository),
    RenameSubject(repository),
    DeleteSubject(repository),
    CountNotes(repository),
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'stream → emits [loading, success] with the subjects',
    build: () {
      when(() => repository.watchSubjects())
          .thenAnswer((_) => Stream.value([java]));
      return buildCubit();
    },
    act: (cubit) => cubit.subscribe(),
    expect: () => [
      const SubjectsState(status: SubjectsStatus.loading),
      const SubjectsState(status: SubjectsStatus.success, subjects: [java]),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'stream error → emits [loading, failure] with the message, not an empty list',
    build: () {
      when(() => repository.watchSubjects()).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.subscribe(),
    expect: () => [
      const SubjectsState(status: SubjectsStatus.loading),
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'updates live when the stream emits again (AC2)',
    build: () {
      final controller = StreamController<List<Subject>>();
      when(() => repository.watchSubjects()).thenAnswer((_) {
        Future.microtask(() {
          controller.add(const []);
          controller.add(const [java]);
        });
        return controller.stream;
      });
      return buildCubit();
    },
    act: (cubit) => cubit.subscribe(),
    wait: Duration.zero,
    expect: () => [
      const SubjectsState(status: SubjectsStatus.loading),
      const SubjectsState(status: SubjectsStatus.success),
      const SubjectsState(status: SubjectsStatus.success, subjects: [java]),
    ],
  );

  test('createSubject returns true on success', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});

    final ok = await buildCubit().createSubject(
      name: 'Maths',
      colorValue: SubjectPalette.blue,
    );

    expect(ok, isTrue);
  });

  blocTest<SubjectsCubit, SubjectsState>(
    'a failed action emits a one-off actionError and keeps the list',
    build: buildCubit,
    seed: () =>
        const SubjectsState(status: SubjectsStatus.success, subjects: [java]),
    act: (cubit) =>
        cubit.createSubject(name: '', colorValue: SubjectPalette.red),
    expect: () => [
      const SubjectsState(
        status: SubjectsStatus.success,
        subjects: [java],
        actionError: 'Name is required',
      ),
      const SubjectsState(status: SubjectsStatus.success, subjects: [java]),
    ],
  );

  test('countNotes returns the count, or null on failure', () async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 2);
    when(() => repository.countNotes('bad'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));
    final cubit = buildCubit();

    expect(await cubit.countNotes('s1'), 2);
    expect(await cubit.countNotes('bad'), isNull);
  });

  test('deleteSubject and renameSubject go through the use cases', () async {
    when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});
    when(() => repository.renameSubject(subjectId: 's1', name: 'Java'))
        .thenAnswer((_) async {});
    final cubit = buildCubit();

    expect(await cubit.deleteSubject('s1'), isTrue);
    expect(await cubit.renameSubject(subjectId: 's1', name: 'Java'), isTrue);
  });
}
