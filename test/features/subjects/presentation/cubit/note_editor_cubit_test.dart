import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/create_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/update_note.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.state.dart';

import '../../../../mocks/mock_notes_repository.dart';

void main() {
  late MockNotesRepository repository;
  const stored = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Alkenes',
    content: 'Double bonds',
    summary: 'Short',
  );

  setUp(() => repository = MockNotesRepository());

  NoteEditorCubit buildCubit() => NoteEditorCubit(
    GetNote(repository),
    CreateNote(repository),
    UpdateNote(repository),
    DeleteNote(repository),
  );

  void stubCreate() => when(
    () => repository.createNote(
      subjectId: any(named: 'subjectId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  ).thenAnswer((_) async {});

  void stubUpdate() => when(
    () => repository.updateNote(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  ).thenAnswer((_) async {});

  group('typing', () {
    test('canSave turns on with a title and off for a blank one', () {
      final cubit = buildCubit()..start();
      expect(cubit.state.canSave, isFalse);
      cubit.setTitle('Intro');
      expect(cubit.state.canSave, isTrue);
      cubit.setTitle('   ');
      expect(cubit.state.canSave, isFalse);
    });

    test('keeps the raw title while typing (spaces are not stripped)', () {
      final cubit = buildCubit()..setTitle('Intro to ');
      expect(cubit.state.title, 'Intro to ');
    });

    test('isDirty compares against the values the editor opened with', () {
      final cubit = buildCubit()..start(title: 'A', content: 'B');
      expect(cubit.state.isDirty, isFalse);
      cubit.setContent('B!');
      expect(cubit.state.isDirty, isTrue);
    });
  });

  group('load', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [loading, ready] with the stored title and content',
      build: () {
        when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
            .thenAnswer((_) async => stored);
        return buildCubit();
      },
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.loading),
        const NoteEditorState(
          status: NoteEditorStatus.ready,
          title: 'Alkenes',
          content: 'Double bonds',
          initialTitle: 'Alkenes',
          initialContent: 'Double bonds',
          note: stored,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.isDirty, isFalse);
        expect(cubit.state.canSave, isTrue);
      },
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'a deleted note emits notFound with "This note was deleted"',
      build: () {
        when(() => repository.getNote(subjectId: 's1', noteId: 'gone'))
            .thenThrow(const NotFoundFailure('This note was deleted'));
        return buildCubit();
      },
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'gone'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.loading),
        const NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'a network error emits loadFailure (Retry)',
      build: () {
        when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
            .thenThrow(const NetworkFailure('No connection. Try again.'));
        return buildCubit();
      },
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.loading),
        const NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save guard', () {
    test('never saves an existing note that has not loaded', () async {
      final cubit = buildCubit();
      // Typing while nothing is loaded (state has no note).
      cubit.setTitle('Overwrite');

      await cubit.saveNote(subjectId: 's1', noteId: 'n1');

      verifyZeroInteractions(repository);
      expect(cubit.state.status, isNot(NoteEditorStatus.saving));
    });

    test('Save is disabled while loading and after a failed load', () {
      expect(
        const NoteEditorState(
          status: NoteEditorStatus.loading,
          title: 'x',
        ).canSave,
        isFalse,
      );
      expect(
        const NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          title: 'x',
        ).canSave,
        isFalse,
      );
    });
  });

  group('save', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'new note: emits [saving, saved] and creates with a trimmed title',
      build: () {
        stubCreate();
        return buildCubit();
      },
      seed: () => const NoteEditorState(title: '  Intro  ', content: 'Body'),
      act: (cubit) => cubit.saveNote(subjectId: 's1'),
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.saving,
        ),
        isA<NoteEditorState>()
            .having((s) => s.status, 'status', NoteEditorStatus.saved)
            .having((s) => s.isDirty, 'isDirty', isFalse),
      ],
      verify: (_) => verify(
        () => repository.createNote(
          subjectId: 's1',
          title: 'Intro',
          content: 'Body',
        ),
      ).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'loaded note: updates with the edited text, never blanks, never creates',
      build: () {
        when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
            .thenAnswer((_) async => stored);
        stubUpdate();
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.load(subjectId: 's1', noteId: 'n1');
        cubit.setTitle('Alkenes 2');
        await cubit.saveNote(subjectId: 's1', noteId: 'n1');
      },
      verify: (_) {
        verify(
          () => repository.updateNote(
            subjectId: 's1',
            noteId: 'n1',
            title: 'Alkenes 2',
            content: 'Double bonds',
          ),
        ).called(1);
        verifyNever(
          () => repository.createNote(
            subjectId: any(named: 'subjectId'),
            title: any(named: 'title'),
            content: any(named: 'content'),
          ),
        );
      },
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'blank title: emits a validation error and never calls Firestore',
      build: buildCubit,
      seed: () => const NoteEditorState(title: '   '),
      act: (cubit) => cubit.saveNote(subjectId: 's1'),
      expect: () => [
        isA<NoteEditorState>()
            .having((s) => s.status, 'status', NoteEditorStatus.error)
            .having((s) => s.errorMessage, 'errorMessage', 'Title is required'),
      ],
      verify: (_) => verifyZeroInteractions(repository),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'repository failure: emits [saving, error] with the message',
      build: () {
        when(
          () => repository.createNote(
            subjectId: any(named: 'subjectId'),
            title: any(named: 'title'),
            content: any(named: 'content'),
          ),
        ).thenThrow(const NetworkFailure('No connection. Try again.'));
        return buildCubit();
      },
      seed: () => const NoteEditorState(title: 'Intro'),
      act: (cubit) => cubit.saveNote(subjectId: 's1'),
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.saving,
        ),
        isA<NoteEditorState>()
            .having((s) => s.status, 'status', NoteEditorStatus.error)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              'No connection. Try again.',
            ),
      ],
    );
  });

  blocTest<NoteEditorCubit, NoteEditorState>(
    'deleteNote emits deleted',
    build: () {
      when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: stored),
    act: (cubit) => cubit.deleteNote(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      isA<NoteEditorState>().having(
        (s) => s.status,
        'status',
        NoteEditorStatus.deleted,
      ),
    ],
  );
}
