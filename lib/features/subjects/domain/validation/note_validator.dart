/// Note field rules from docs/specs/subjects-notes.md (AC9). Pure Dart.
class NoteValidator {
  const NoteValidator._();

  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  /// Returns an error message, or null when the title is valid (1–80 after trim).
  static String? validateTitle(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return 'Title is required';
    if (trimmed.length > maxTitleLength) {
      return 'Title must be at most $maxTitleLength characters';
    }
    return null;
  }

  /// Returns an error message, or null when content is within 20 000 chars.
  static String? validateContent(String content) {
    if (content.length > maxContentLength) {
      return 'Content must be at most $maxContentLength characters';
    }
    return null;
  }

  static bool canSave({required String title, required String content}) =>
      validateTitle(title) == null && validateContent(content) == null;
}
