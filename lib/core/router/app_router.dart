import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/di/injection.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/login_page.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/profile_page.dart';
import 'package:study_budy_exam/features/auth/presentation/pages/register_page.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:study_budy_exam/features/study_tools/presentation/pages/study_hub_page.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:study_budy_exam/features/subjects/presentation/pages/note_editor_page.dart';
import 'package:study_budy_exam/features/subjects/presentation/pages/subject_notes_page.dart';
import 'package:study_budy_exam/features/subjects/presentation/pages/subjects_page.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const subjects = '/subjects';
  static const profile = '/profile';

  static String subjectNotes(String subjectId) => '/subjects/$subjectId';

  static String newNote(String subjectId) => '/subjects/$subjectId/notes/new';

  static String note(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';

  static String study(String subjectId, String noteId, {String? tab}) =>
      '/subjects/$subjectId/notes/$noteId/study'
      '${tab == null ? '' : '?tab=$tab'}';

  /// Routes reachable without being signed in.
  static const public = {login, register, forgotPassword};

  /// Routes a signed-in user is sent away from.
  static const signedOutOnly = {login, register};
}

/// Pure redirect rule, kept separate so it can be unit tested.
///
/// - signed out on a protected route → `/login`
/// - signed in on `/login` or `/register` → `/subjects`
String? authRedirect({required bool isSignedIn, required String location}) {
  if (!isSignedIn && !AppRoutes.public.contains(location)) {
    return AppRoutes.login;
  }
  if (isSignedIn && AppRoutes.signedOutOnly.contains(location)) {
    return AppRoutes.subjects;
  }
  return null;
}

GoRouter createAppRouter({
  required bool Function() isSignedIn,
  required Listenable refreshListenable,
}) {
  return GoRouter(
    initialLocation: AppRoutes.subjects,
    refreshListenable: refreshListenable,
    redirect: (context, state) =>
        authRedirect(isSignedIn: isSignedIn(), location: state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<SubjectsCubit>()..subscribe(),
          child: const SubjectsPage(),
        ),
      ),
      GoRoute(
        path: '/subjects/:subjectId',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          return BlocProvider(
            create: (_) => sl<NotesCubit>()..subscribe(subjectId),
            child: SubjectNotesPage(
              subjectId: subjectId,
              subjectName: state.extra as String?,
            ),
          );
        },
      ),
      // `new` must be declared before `:noteId` so it is not read as an id.
      GoRoute(
        path: '/subjects/:subjectId/notes/new',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<NoteEditorCubit>(),
          child: NoteEditorPage(
            subjectId: state.pathParameters['subjectId']!,
            subjectName: state.extra as String?,
          ),
        ),
      ),
      GoRoute(
        path: '/subjects/:subjectId/notes/:noteId',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<NoteEditorCubit>(),
          child: NoteEditorPage(
            subjectId: state.pathParameters['subjectId']!,
            noteId: state.pathParameters['noteId']!,
            subjectName: state.extra as String?,
          ),
        ),
      ),
      GoRoute(
        path: '/subjects/:subjectId/notes/:noteId/study',
        builder: (context, state) {
          final subjectId = state.pathParameters['subjectId']!;
          final noteId = state.pathParameters['noteId']!;
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    sl<StudyHubCubit>()
                      ..load(subjectId: subjectId, noteId: noteId),
              ),
              BlocProvider(create: (_) => sl<SummaryCubit>()),
              BlocProvider(create: (_) => sl<QuizCubit>()),
              BlocProvider(create: (_) => sl<FlashcardsCubit>()),
            ],
            child: StudyHubPage(
              subjectId: subjectId,
              noteId: noteId,
              initialTab: state.uri.queryParameters['tab'] ?? 'summary',
            ),
          );
        },
      ),
    ],
  );
}
