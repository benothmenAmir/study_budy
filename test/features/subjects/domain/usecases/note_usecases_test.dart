import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/create_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/update_note.dart';

import '../../../../mocks/mock_notes_repository.dart';

void main() {
  late MockNotesRepository repository;
  const network = NetworkFailure('No connection. Try again.');

  setUp(() => repository = MockNotesRepository());

  group('CreateNote', () {
    test('creates with a trimmed title', () async {
      when(
        () => repository.createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async {});

      await CreateNote(repository)(
        subjectId: 's1',
        title: ' Intro ',
        content: 'Body',
      );

      verify(
        () => repository.createNote(
          subjectId: 's1',
          title: 'Intro',
          content: 'Body',
        ),
      ).called(1);
    });

    test('rethrows a repository failure', () {
      when(
        () => repository.createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenThrow(network);

      expect(
        CreateNote(repository)(subjectId: 's1', title: 'Intro', content: ''),
        throwsA(network),
      );
    });

    test('validates title (1–80) and content (≤ 20 000) first', () {
      final create = CreateNote(repository);
      expect(
        create(subjectId: 's1', title: ' ', content: ''),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        create(subjectId: 's1', title: 'a' * 81, content: ''),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        create(subjectId: 's1', title: 'Intro', content: 'a' * 20001),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('UpdateNote', () {
    test('updates with a trimmed title', () async {
      when(
        () => repository.updateNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async {});

      await UpdateNote(repository)(
        subjectId: 's1',
        noteId: 'n1',
        title: ' New ',
        content: 'Body',
      );

      verify(
        () => repository.updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'New',
          content: 'Body',
        ),
      ).called(1);
    });

    test('rethrows a repository failure', () {
      when(
        () => repository.updateNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenThrow(network);

      expect(
        UpdateNote(repository)(
          subjectId: 's1',
          noteId: 'n1',
          title: 'New',
          content: '',
        ),
        throwsA(network),
      );
    });

    test('never sends a blank title', () {
      expect(
        UpdateNote(repository)(
          subjectId: 's1',
          noteId: 'n1',
          title: '',
          content: 'x',
        ),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });
  });

  group('DeleteNote', () {
    test('deletes through the repository', () async {
      when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async {});
      await DeleteNote(repository)(subjectId: 's1', noteId: 'n1');
      verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .called(1);
    });

    test('rethrows a repository failure', () {
      when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(network);
      expect(
        () => DeleteNote(repository)(subjectId: 's1', noteId: 'n1'),
        throwsA(network),
      );
    });
  });

  group('GetNote', () {
    test('returns the note', () async {
      const note = Note(id: 'n1', subjectId: 's1', title: 'T', content: 'C');
      when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async => note);
      expect(await GetNote(repository)(subjectId: 's1', noteId: 'n1'), note);
    });

    test('rethrows NotFoundFailure', () {
      when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      expect(
        () => GetNote(repository)(subjectId: 's1', noteId: 'n1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
