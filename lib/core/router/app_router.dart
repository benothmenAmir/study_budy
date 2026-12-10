import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const _PlaceholderPage('Login'),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const _PlaceholderPage('Register'),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const _PlaceholderPage('Forgot password'),
    ),
    GoRoute(
      path: '/subjects',
      builder: (context, state) => const _PlaceholderPage('Subjects'),
    ),
    GoRoute(
      path: '/subjects/:subjectId',
      builder: (context, state) => const _PlaceholderPage('Subject notes'),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/new',
      builder: (context, state) => const _PlaceholderPage('New note'),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId',
      builder: (context, state) => const _PlaceholderPage('Note editor'),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId/study',
      builder: (context, state) => const _PlaceholderPage('Study hub'),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const _PlaceholderPage('Profile'),
    ),
  ],
);

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('This is the $title screen')),
    );
  }
}
