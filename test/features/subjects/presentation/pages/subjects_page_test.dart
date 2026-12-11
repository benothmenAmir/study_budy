import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
import 'package:study_budy_exam/features/subjects/presentation/pages/subjects_page.dart';

import '../../../../mocks/mock_subjects_repository.dart';

const _java = Subject(id: 's1', name: 'JAVA', colorValue: SubjectPalette.red);

void main() {
  late MockSubjectsRepository repository;

  setUp(() => repository = MockSubjectsRepository());

  Future<void> pumpPage(
    WidgetTester tester,
    Stream<List<Subject>> stream,
  ) async {
    when(() => repository.watchSubjects()).thenAnswer((_) => stream);
    final router = GoRouter(
      initialLocation: '/subjects',
      routes: [
        GoRoute(
          path: '/subjects',
          builder: (_, _) => BlocProvider(
            create: (_) => SubjectsCubit(
              WatchSubjects(repository),
              CreateSubject(repository),
              RenameSubject(repository),
              DeleteSubject(repository),
              CountNotes(repository),
            )..subscribe(),
            child: const SubjectsPage(),
          ),
        ),
        GoRoute(
          path: '/subjects/:id',
          builder: (_, state) =>
              Text('notes:${state.pathParameters['id']}:${state.extra}'),
        ),
        GoRoute(path: '/profile', builder: (_, _) => const Text('profile')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
  }

  testWidgets('shows a progress indicator while loading', (tester) async {
    await pumpPage(tester, StreamController<List<Subject>>().stream);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error with Retry, never an empty list', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Stream.error(const NetworkFailure('No connection. Try again.')),
    );
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('No subjects yet'), findsNothing);
  });

  testWidgets('AC1: empty state renders the create button', (tester) async {
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();

    expect(find.text('No subjects yet'), findsOneWidget);
    expect(find.text('Create your first subject'), findsOneWidget);
  });

  testWidgets('AC3: each tile shows its color and name, in stream order', (
    tester,
  ) async {
    const second = Subject(
      id: 's2',
      name: 'Maths',
      colorValue: SubjectPalette.blue,
    );
    await pumpPage(tester, Stream.value(const [_java, second]));
    await tester.pump();

    expect(find.text('JAVA'), findsOneWidget);
    expect(find.text('Maths'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('JAVA')).dy,
      lessThan(tester.getTopLeft(find.text('Maths')).dy),
    );
    final tiles = tester
        .widgetList<Container>(find.byKey(const Key('subjectColorTile')))
        .map((c) => (c.decoration! as BoxDecoration).color)
        .toList();
    expect(tiles, [
      const Color(SubjectPalette.red),
      const Color(SubjectPalette.blue),
    ]);
  });

  testWidgets('AC2: the sheet creates a subject with the picked color', (
    tester,
  ) async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();

    await tester.tap(find.text('New subject'));
    await tester.pumpAndSettle();
    final create = find.byKey(const Key('subjectSaveButton'));
    expect(tester.widget<FilledButton>(create).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('subjectNameField')), ' TD ');
    await tester.tap(find.byKey(const Key('subjectColor6'))); // purple
    await tester.pump();
    expect(tester.widget<FilledButton>(create).onPressed, isNotNull);
    await tester.tap(create);
    await tester.pumpAndSettle();

    verify(
      () => repository.createSubject(
        name: 'TD',
        colorValue: SubjectPalette.purple,
      ),
    ).called(1);
  });

  testWidgets('the sheet offers exactly 8 colors', (tester) async {
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();
    await tester.tap(find.text('Create your first subject'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('subjectColor$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('subjectColor8')), findsNothing);
  });

  testWidgets('AC4: rename from the tile menu', (tester) async {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});
    await pumpPage(tester, Stream.value(const [_java]));
    await tester.pump();

    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(find.text('Rename subject'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('subjectNameField')), 'Java 2');
    await tester.tap(find.byKey(const Key('subjectSaveButton')));
    await tester.pumpAndSettle();

    verify(() => repository.renameSubject(subjectId: 's1', name: 'Java 2'))
        .called(1);
  });

  testWidgets('AC5: delete asks "Delete <name> and its N notes?"', (
    tester,
  ) async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 3);
    when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});
    await pumpPage(tester, Stream.value(const [_java]));
    await tester.pump();

    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete JAVA and its 3 notes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    verify(() => repository.deleteSubject('s1')).called(1);
  });

  testWidgets('AC5: cancelling the delete keeps the subject', (tester) async {
    when(() => repository.countNotes('s1')).thenAnswer((_) async => 1);
    await pumpPage(tester, Stream.value(const [_java]));
    await tester.pump();

    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete JAVA and its 1 note?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => repository.deleteSubject(any()));
  });

  testWidgets('tapping a subject opens its notes with the name', (
    tester,
  ) async {
    await pumpPage(tester, Stream.value(const [_java]));
    await tester.pump();

    await tester.tap(find.text('JAVA'));
    await tester.pumpAndSettle();

    expect(find.text('notes:s1:JAVA'), findsOneWidget);
  });

  testWidgets('the app bar profile icon opens /profile', (tester) async {
    await pumpPage(tester, Stream.value(const []));
    await tester.pump();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('profile'), findsOneWidget);
  });
}
