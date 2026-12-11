import 'package:firebase_ai/firebase_ai.dart';
import 'package:study_budy_exam/features/study_tools/data/datasources/gemini_client.dart';

/// Fake Gemini: returns [response] (or throws [error]) and records prompts.
class FakeGeminiClient implements GeminiClient {
  FakeGeminiClient({this.response = '', this.error});

  String response;
  Object? error;
  final prompts = <String>[];
  final schemas = <Schema?>[];

  @override
  Future<String> generate(String prompt, {Schema? responseSchema}) async {
    prompts.add(prompt);
    schemas.add(responseSchema);
    final failure = error;
    if (failure != null) throw failure;
    return response;
  }
}
