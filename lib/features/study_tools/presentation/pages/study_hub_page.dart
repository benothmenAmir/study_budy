import 'package:flutter/material.dart';

/// `/subjects/:subjectId/notes/:noteId/study`.
///
/// Placeholder so the F2 Study buttons (AC12) have a destination. F3
/// (docs/specs/ai-study-tools.md) replaces it with the real study hub.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
    this.initialTab = 'summary',
  });

  final String subjectId;
  final String noteId;
  final String initialTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'AI study tools (summary, quiz, flashcards) are coming soon.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
