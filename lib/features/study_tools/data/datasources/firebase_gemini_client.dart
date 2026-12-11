import 'package:firebase_ai/firebase_ai.dart';

import 'package:study_budy_exam/core/ai/ai_config.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/study_tools/data/datasources/gemini_client.dart';

/// Gemini Developer API through Firebase AI Logic. No API key in the app:
/// requests go through Firebase and are protected by App Check.
class FirebaseGeminiClient implements GeminiClient {
  FirebaseGeminiClient({FirebaseAI? ai}) : _ai = ai ?? FirebaseAI.googleAI();

  final FirebaseAI _ai;

  static const genericMessage = "AI couldn't generate this. Try again.";
  static const busyMessage = 'AI is busy right now. Try again later.';
  static const appCheckMessage =
      'AI request was blocked by App Check. In debug builds, register the '
      'debug token (see docs/known-limitations.md).';
  static const notSetUpMessage =
      'AI is not set up for this Firebase project (Firebase AI Logic / '
      'Gemini Developer API).';

  @override
  Future<String> generate(String prompt, {Schema? responseSchema}) async {
    final model = _ai.generativeModel(
      model: AiConfig.model,
      generationConfig: responseSchema == null
          ? null
          : GenerationConfig(
              responseMimeType: 'application/json',
              responseSchema: responseSchema,
            ),
    );
    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null || text.trim().isEmpty) {
        throw const AiFailure(genericMessage);
      }
      return text;
    } on Failure {
      rethrow;
    } on QuotaExceeded {
      throw const AiFailure(busyMessage);
    } on InvalidApiKey {
      throw const AiFailure(notSetUpMessage);
    } on ServiceApiNotEnabled {
      throw const AiFailure(notSetUpMessage);
    } on FirebaseAIException catch (error) {
      throw AiFailure(messageFor(error.message));
    } catch (error) {
      throw AiFailure(messageFor(error.toString()));
    }
  }

  /// Turns a raw Gemini / Firebase error into a clear, user-safe message.
  static String messageFor(String raw) {
    final text = raw.toLowerCase();
    if (text.contains('app check') ||
        text.contains('appcheck') ||
        text.contains('401') ||
        text.contains('403') ||
        text.contains('permission_denied') ||
        text.contains('unauthenticated')) {
      return appCheckMessage;
    }
    if (text.contains('429') ||
        text.contains('quota') ||
        text.contains('resource_exhausted') ||
        text.contains('unavailable') ||
        text.contains('503') ||
        text.contains('overloaded')) {
      return busyMessage;
    }
    return genericMessage;
  }
}
