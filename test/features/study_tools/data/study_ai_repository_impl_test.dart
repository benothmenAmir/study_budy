import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/data/datasources/firebase_gemini_client.dart';
import 'package:study_budy_exam/features/study_tools/data/repositories/study_ai_repository_impl.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

import '../../../mocks/fake_gemini_client.dart';
import '../../../mocks/study_fixtures.dart';

void main() {
  test('AC12: the prompt contains only the note title and content', () async {
    final note = Note(
      id: 'secret-note-id',
      subjectId: 'secret-subject-id',
      title: 'Alkenes',
      content: longNote.content,
      summary: 'secret old summary',
    );
    final client = FakeGeminiClient(response: '{"bullets": ["a","b","c"]}');

    await StudyAiRepositoryImpl(client).summarize(note);

    final prompt = client.prompts.single;
    expect(prompt, contains('Alkenes'));
    expect(prompt, contains(longNote.content));
    expect(prompt, isNot(contains('secret')));
  });

  test('asks for the note language', () async {
    final client = FakeGeminiClient(response: '{"bullets": ["a","b","c"]}');
    await StudyAiRepositoryImpl(client).summarize(longNote);
    expect(client.prompts.single, contains('same language as the note'));
  });

  test('uses structured output (a schema) for every tool', () async {
    final client = FakeGeminiClient(response: quizJson());
    await StudyAiRepositoryImpl(client).generateQuiz(longNote);
    expect(client.schemas.single, isNotNull);
  });

  test('a Gemini failure surfaces as AiFailure', () {
    final client = FakeGeminiClient(
      error: const AiFailure(FirebaseGeminiClient.busyMessage),
    );
    expect(
      StudyAiRepositoryImpl(client).generateFlashcards(longNote),
      throwsA(
        isA<AiFailure>().having(
          (f) => f.message,
          'message',
          FirebaseGeminiClient.busyMessage,
        ),
      ),
    );
  });

  group('FirebaseGeminiClient.messageFor', () {
    test('App Check / 401 / 403 errors get the App Check message', () {
      for (final raw in [
        'App Check token is invalid',
        'HTTP 403 PERMISSION_DENIED',
        'Request failed with status 401',
      ]) {
        expect(
          FirebaseGeminiClient.messageFor(raw),
          FirebaseGeminiClient.appCheckMessage,
          reason: raw,
        );
      }
    });

    test('quota / overload errors get the busy message', () {
      expect(
        FirebaseGeminiClient.messageFor('429 RESOURCE_EXHAUSTED quota'),
        FirebaseGeminiClient.busyMessage,
      );
    });

    test('anything else gets the generic retry message', () {
      expect(
        FirebaseGeminiClient.messageFor('boom'),
        "AI couldn't generate this. Try again.",
      );
    });
  });
}
