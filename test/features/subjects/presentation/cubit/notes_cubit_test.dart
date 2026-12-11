import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/watch_notes.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.state.dart';

import '../../../../mocks/mock_notes_repository.dart';

void main() {
  late MockNotesRepository repository;
  const note = Note(id: 'n1', subjectId: 's1', title: 'Intro', content: '');

  setUp(() => repository = MockNotesRepository());

  NotesCubit buildCubit() =>
      NotesCubit(WatchNotes(repository), DeleteNote(repository));

  blocTest<NotesCubit, NotesState>(
    'stream → emits [loading, success]',
    build: () {
      when(() => repository.watchNotes('s1'))
          .thenAnswer((_) => Stream.value([note]));
      return buildCubit();
    },
    act: (cubit) => cubit.subscribe('s1'),
    expect: () => [
      const NotesState(status: NotesStatus.loading),
      const NotesState(status: NotesStatus.success, notes: [note]),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'stream error → emits [loading, failure]',
    build: () {
      when(() => repository.watchNotes('s1')).thenAnswer(
        (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.subscribe('s1'),
    expect: () => [
      const NotesState(status: NotesStatus.loading),
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'deleteNote failure emits a one-off actionError',
    build: () {
      when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () => const NotesState(status: NotesStatus.success, notes: [note]),
    act: (cubit) => cubit.deleteNote(subjectId: 's1', noteId: 'n1'),
    expect: () => [
      const NotesState(
        status: NotesStatus.success,
        notes: [note],
        actionError: 'No connection. Try again.',
      ),
      const NotesState(status: NotesStatus.success, notes: [note]),
    ],
  );
}
