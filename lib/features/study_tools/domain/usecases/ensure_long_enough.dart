import 'package:study_budy_exam/core/ai/ai_config.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/note.dart';

const shortNoteMessage = 'Write at least 200 characters to use AI tools';

/// AC2: AI tools need at least [AiConfig.minNoteLength] characters.
bool isLongEnoughForAi(Note note) =>
    note.content.trim().length >= AiConfig.minNoteLength;

void ensureLongEnoughForAi(Note note) {
  if (!isLongEnoughForAi(note)) {
    throw const ValidationFailure(shortNoteMessage);
  }
}
