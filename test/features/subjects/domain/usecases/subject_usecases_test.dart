import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/count_notes.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/create_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/delete_subject.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/subject/rename_subject.dart';

import '../../../../mocks/mock_subjects_repository.dart';

void main() {
  late MockSubjectsRepository repository;
  const network = NetworkFailure('No connection. Try again.');

  setUp(() => repository = MockSubjectsRepository());

  group('CreateSubject', () {
    test('creates with a trimmed name and a palette color', () async {
      when(
        () => repository.createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenAnswer((_) async {});

      await CreateSubject(repository)(
        name: '  Maths  ',
        colorValue: SubjectPalette.blue,
      );

      verify(
        () => repository.createSubject(
          name: 'Maths',
          colorValue: SubjectPalette.blue,
        ),
      ).called(1);
    });

    test('rethrows a repository failure', () {
      when(
        () => repository.createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(network);

      expect(
        CreateSubject(repository)(
          name: 'Maths',
          colorValue: SubjectPalette.red,
        ),
        throwsA(network),
      );
    });

    test('rejects a blank or 41-char name without calling Firestore', () {
      final create = CreateSubject(repository);
      expect(
        create(name: '   ', colorValue: SubjectPalette.red),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        create(name: 'a' * 41, colorValue: SubjectPalette.red),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });

    test('rejects a color outside the palette of 8', () {
      expect(
        CreateSubject(repository)(name: 'Maths', colorValue: 0xFF000000),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('RenameSubject', () {
    test('renames with a trimmed name', () async {
      when(
        () => repository.renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) async {});

      await RenameSubject(repository)(subjectId: 's1', name: ' Java ');

      verify(() => repository.renameSubject(subjectId: 's1', name: 'Java'))
          .called(1);
    });

    test('rethrows a repository failure', () {
      when(
        () => repository.renameSubject(
          subjectId: any(named: 'subjectId'),
          name: any(named: 'name'),
        ),
      ).thenThrow(network);

      expect(
        RenameSubject(repository)(subjectId: 's1', name: 'Java'),
        throwsA(network),
      );
    });

    test('rejects a blank name', () {
      expect(
        RenameSubject(repository)(subjectId: 's1', name: ' '),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('DeleteSubject', () {
    test('deletes through the repository', () async {
      when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});
      await DeleteSubject(repository)('s1');
      verify(() => repository.deleteSubject('s1')).called(1);
    });

    test('rethrows a repository failure', () {
      when(() => repository.deleteSubject('s1')).thenThrow(network);
      expect(() => DeleteSubject(repository)('s1'), throwsA(network));
    });
  });

  group('CountNotes', () {
    test('returns the count', () async {
      when(() => repository.countNotes('s1')).thenAnswer((_) async => 4);
      expect(await CountNotes(repository)('s1'), 4);
    });

    test('rethrows a repository failure', () {
      when(() => repository.countNotes('s1')).thenThrow(network);
      expect(() => CountNotes(repository)('s1'), throwsA(network));
    });
  });
}
