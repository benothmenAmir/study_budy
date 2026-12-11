import 'dart:convert';

import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

/// A note long enough for AI tools (≥ 200 characters).
final longNote = Note(
  id: 'n1',
  subjectId: 's1',
  title: 'Alkenes',
  content: 'Alkenes contain a carbon-carbon double bond. ' * 6,
);

const shortNote = Note(
  id: 'n2',
  subjectId: 's1',
  title: 'Short',
  content: 'Too short for AI.',
);

String quizJson({int count = 5, int options = 4, int correctIndex = 1}) =>
    jsonEncode({
      'questions': [
        for (var i = 0; i < count; i++)
          {
            'question': 'Question $i?',
            'options': [for (var o = 0; o < options; o++) 'Option $o'],
            'correctIndex': correctIndex,
            'explanation': 'Because $i.',
          },
      ],
    });

String flashcardsJson({int count = 8, String back = 'An answer.'}) =>
    jsonEncode({
      'cards': [
        for (var i = 0; i < count; i++) {'front': 'Term $i', 'back': back},
      ],
    });
