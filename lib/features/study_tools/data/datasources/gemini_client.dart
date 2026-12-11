import 'package:firebase_ai/firebase_ai.dart';

/// The one place that talks to Gemini. `GenerativeModel` is a final class and
/// can't be mocked, so tests use a fake of this interface instead.
abstract interface class GeminiClient {
  /// Returns the model's text. With [responseSchema], the text is JSON.
  /// Throws [AiFailure] when the call fails.
  Future<String> generate(String prompt, {Schema? responseSchema});
}
