import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:study_budy_exam/core/theme/app_theme.dart';

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyBuddy',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
