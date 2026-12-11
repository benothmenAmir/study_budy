import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/create_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/get_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/update_note.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/pages/note_editor_page.dart';

import '../../../../mocks/mock_notes_repository.dart';

final _title = find.byKey(const Key('noteTitleField'));
final _content = find.byKey(const Key('noteContentField'));
final _save = find.byKey(const Key('noteSaveButton'));

const _stored = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'Alkenes',
  content: 'Double bonds',
);

void main() {
  late MockNotesRepository repository;

  setUp(() => repository = MockNotesRepository());

  /// Home route with an "open" button that pushes the editor, like the app.
  Future<void> openEditor(
    WidgetTester tester, {
    String? noteId,
    bool settle = true,
  }) async {
    final path = noteId == null
        ? '/subjects/s1/notes/new'
        : '/subjects/s1/notes/$noteId';
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(path, extra: 'Chemistry'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/subjects/:subjectId/notes/:noteId/study',
          builder: (_, state) =>
              Text('study:${state.uri.queryParameters['tab']}'),
        ),
        GoRoute(
          path: '/subjects/:subjectId/notes/:noteId',
          builder: (_, state) {
            final id = state.pathParameters['noteId']!;
            return BlocProvider(
              create: (_) => NoteEditorCubit(
                GetNote(repository),
                CreateNote(repository),
                UpdateNote(repository),
                DeleteNote(repository),
              ),
              child: NoteEditorPage(
                subjectId: state.pathParameters['subjectId']!,
                noteId: id == 'new' ? null : id,
                subjectName: state.extra as String?,
              ),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('open'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // A spinner never settles: just let the route transition finish.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  void stubGet(Future<Note> Function() answer) =>
      when(() => repository.getNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) => answer());

  void stubUpdate() => when(
    () => repository.updateNote(
      subjectId: any(named: 'subjectId'),
      noteId: any(named: 'noteId'),
      title: any(named: 'title'),
      content: any(named: 'content'),
    ),
  ).thenAnswer((_) async {});

  bool saveEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(_save).onPressed != null;

  String fieldText(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

  group('new note: counters and Save', () {
    testWidgets('typing updates the title and content counters', (
      tester,
    ) async {
      await openEditor(tester);
      expect(find.text('0/80'), findsOneWidget);
      expect(find.text('0/20000'), findsOneWidget);

      await tester.enterText(_title, 'Intro');
      await tester.enterText(_content, 'Hello world');
      await tester.pump();

      expect(find.text('5/80'), findsOneWidget);
      expect(find.text('11/20000'), findsOneWidget);
    });

    testWidgets('one counter per field, directly under it', (tester) async {
      await openEditor(tester);

      expect(find.textContaining('/80'), findsOneWidget);
      expect(find.textContaining('/20000'), findsOneWidget);
      expect(
        find.descendant(of: _title, matching: find.text('0/80')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _content, matching: find.text('0/20000')),
        findsOneWidget,
      );
    });

    testWidgets('Save goes from disabled to enabled, never for blank', (
      tester,
    ) async {
      await openEditor(tester);
      expect(saveEnabled(tester), isFalse);

      await tester.enterText(_title, '    ');
      await tester.pump();
      expect(saveEnabled(tester), isFalse);

      await tester.enterText(_title, 'Intro');
      await tester.pump();
      expect(saveEnabled(tester), isTrue);
    });

    testWidgets('input over the limits is blocked', (tester) async {
      await openEditor(tester);

      await tester.enterText(_title, 'a' * 100);
      await tester.enterText(_content, 'b' * 20050);
      await tester.pump();

      expect(fieldText(tester, _title).length, 80);
      expect(fieldText(tester, _content).length, 20000);
      expect(find.text('80/80'), findsOneWidget);
      expect(find.text('20000/20000'), findsOneWidget);
    });

    testWidgets('Save creates the note and returns to the list (AC10)', (
      tester,
    ) async {
      when(
        () => repository.createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async {});
      await openEditor(tester);

      await tester.enterText(_title, '  Intro  ');
      await tester.enterText(_content, 'Body');
      await tester.pump();
      await tester.tap(_save);
      await tester.pumpAndSettle();

      verify(
        () => repository.createNote(
          subjectId: 's1',
          title: 'Intro',
          content: 'Body',
        ),
      ).called(1);
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('shows the subject name under the title', (tester) async {
      await openEditor(tester);
      expect(find.text('New Note'), findsOneWidget);
      expect(find.text('Chemistry'), findsOneWidget);
    });

    testWidgets('a new note has no Delete and no Study buttons', (
      tester,
    ) async {
      await openEditor(tester);
      expect(find.byTooltip('Delete'), findsNothing);
      expect(find.text('Study with Gemini AI'), findsNothing);
    });
  });

  group('edit note', () {
    testWidgets('pre-fills the title and content of the stored note', (
      tester,
    ) async {
      stubGet(() async => _stored);
      await openEditor(tester, noteId: 'n1');

      expect(find.text('Edit Note'), findsOneWidget);
      expect(fieldText(tester, _title), 'Alkenes');
      expect(fieldText(tester, _content), 'Double bonds');
      expect(find.text('7/80'), findsOneWidget);
      expect(find.text('12/20000'), findsOneWidget);
    });

    testWidgets('Save updates with the edited text, not blanks', (
      tester,
    ) async {
      stubGet(() async => _stored);
      stubUpdate();
      await openEditor(tester, noteId: 'n1');

      await tester.enterText(_title, 'Alkenes 2');
      await tester.pump();
      await tester.tap(_save);
      await tester.pumpAndSettle();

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
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('while loading, the form is hidden and Save is disabled', (
      tester,
    ) async {
      final pending = Completer<Note>();
      stubGet(() => pending.future);
      await openEditor(tester, noteId: 'n1', settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(_title, findsNothing);
      expect(saveEnabled(tester), isFalse);
      await tester.tap(_save, warnIfMissed: false);
      verifyNever(
        () => repository.updateNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );

      pending.complete(_stored);
      await tester.pumpAndSettle();
      expect(fieldText(tester, _title), 'Alkenes');
    });

    testWidgets('a load error shows Retry, and Retry loads the note', (
      tester,
    ) async {
      var calls = 0;
      stubGet(() async {
        calls++;
        if (calls == 1) throw const NetworkFailure('No connection. Try again.');
        return _stored;
      });
      await openEditor(tester, noteId: 'n1');

      expect(find.text('No connection. Try again.'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(fieldText(tester, _title), 'Alkenes');
    });

    testWidgets('a deleted note shows "This note was deleted" and goes back', (
      tester,
    ) async {
      stubGet(() async => throw const NotFoundFailure('This note was deleted'));
      await openEditor(tester, noteId: 'n1');

      expect(find.text('This note was deleted'), findsOneWidget);
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('Study buttons open the study hub on their tab (AC12)', (
      tester,
    ) async {
      stubGet(() async => _stored);
      await openEditor(tester, noteId: 'n1');

      await tester.tap(find.byKey(const Key('study_quiz')));
      await tester.pumpAndSettle();

      expect(find.text('study:quiz'), findsOneWidget);
    });

    testWidgets('Delete asks for confirmation, then returns (AC13)', (
      tester,
    ) async {
      stubGet(() async => _stored);
      when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async {});
      await openEditor(tester, noteId: 'n1');

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete note?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
          .called(1);
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('cancelling Delete keeps the note', (tester) async {
      stubGet(() async => _stored);
      await openEditor(tester, noteId: 'n1');

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(
        () => repository.deleteNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
        ),
      );
      expect(find.byType(NoteEditorPage), findsOneWidget);
    });
  });

  group('unsaved changes (AC11)', () {
    testWidgets('leaving with changes asks "Discard changes?"', (tester) async {
      await openEditor(tester);
      await tester.enterText(_title, 'Draft');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(NoteEditorPage), findsNothing);
    });

    testWidgets('leaving a just-loaded note does not ask', (tester) async {
      stubGet(() async => _stored);
      await openEditor(tester, noteId: 'n1');

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsNothing);
      expect(find.byType(NoteEditorPage), findsNothing);
    });
  });
}
