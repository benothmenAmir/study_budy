import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/delete_note.dart';
import 'package:study_budy_exam/features/subjects/domain/usecases/note/watch_notes.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/pages/subject_notes_page.dart';

import '../../../../mocks/mock_notes_repository.dart';

final _now = DateTime(2026, 12, 11, 12);

void main() {
  late MockNotesRepository repository;

  setUp(() => repository = MockNotesRepository());

  Future<void> pumpPage(WidgetTester tester, Stream<List<Note>> stream) async {
    when(() => repository.watchNotes('s1')).thenAnswer((_) => stream);
    final router = GoRouter(
      initialLocation: '/subjects/s1',
      routes: [
        GoRoute(
          path: '/subjects/:subjectId',
          builder: (_, _) => BlocProvider(
            create: (_) =>
                NotesCubit(WatchNotes(repository), DeleteNote(repository))
                  ..subscribe('s1'),
            child: SubjectNotesPage(
              subjectId: 's1',
              subjectName: 'Chemistry',
              clock: () => _now,
            ),
          ),
        ),
        GoRoute(
          path: '/subjects/:subjectId/notes/:noteId',
          builder: (_, state) =>
              Text('editor:${state.pathParameters['noteId']}'),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
  }

  testWidgets('shows the subject name and a loading indicator', (tester) async {
    await pumpPage(tester, StreamController<List<Note>>().stream);

    expect(find.text('Chemistry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error with Retry', (tester) async {
    await pumpPage(
      tester,
      Stream.error(const NetworkFailure('No connection. Try again.')),
    );
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('AC7: empty state with a New note button', (tester) async {
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New note'), findsOneWidget);
  });

  testWidgets('AC6: tile shows title, 2-line preview and edited date', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Stream.value([
        Note(
          id: 'n1',
          subjectId: 's1',
          title: 'Alkenes',
          content: 'Line one\nLine two\nLine three',
          updatedAt: _now.subtract(const Duration(hours: 2)),
        ),
      ]),
    );
    await tester.pump();

    expect(find.text('Alkenes'), findsOneWidget);
    final preview = tester.widget<Text>(
      find.text('Line one\nLine two\nLine three'),
    );
    expect(preview.maxLines, 2);
    expect(find.text('Edited 2h ago'), findsOneWidget);
  });

  testWidgets('AC8: the FAB opens the new-note editor', (tester) async {
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('editor:new'), findsOneWidget);
  });

  testWidgets('tapping a note opens it in the editor', (tester) async {
    await pumpPage(
      tester,
      Stream.value(const [
        Note(id: 'n1', subjectId: 's1', title: 'Alkenes', content: ''),
      ]),
    );
    await tester.pump();

    await tester.tap(find.text('Alkenes'));
    await tester.pumpAndSettle();

    expect(find.text('editor:n1'), findsOneWidget);
  });

  testWidgets('deleting from the list asks for confirmation', (tester) async {
    when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async {});
    await pumpPage(
      tester,
      Stream.value(const [
        Note(id: 'n1', subjectId: 's1', title: 'Alkenes', content: ''),
      ]),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('Delete note?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .called(1);
  });
}
