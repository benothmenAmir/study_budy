import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';

/// Subject rules from docs/specs/subjects-notes.md (AC2). Pure Dart.
class SubjectValidator {
  const SubjectValidator._();

  static const int maxNameLength = 40;

  static String? validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name is required';
    if (trimmed.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters';
    }
    return null;
  }

  static String? validateColor(int colorValue) =>
      SubjectPalette.contains(colorValue) ? null : 'Pick a color';
}
