import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/note_validator.dart';

void main() {
  group('validateTitle', () {
    test('accepts 1 to 80 characters', () {
      expect(NoteValidator.validateTitle('A'), isNull);
      expect(NoteValidator.validateTitle('a' * 80), isNull);
    });

    test('rejects a blank title after trim', () {
      expect(NoteValidator.validateTitle('   '), 'Title is required');
    });

    test('rejects more than 80 characters', () {
      expect(NoteValidator.validateTitle('a' * 81), isNotNull);
    });

    test('ignores surrounding spaces when counting', () {
      expect(NoteValidator.validateTitle('  ${'a' * 80}  '), isNull);
    });
  });

  group('validateContent', () {
    test('accepts empty and up to 20 000 characters', () {
      expect(NoteValidator.validateContent(''), isNull);
      expect(NoteValidator.validateContent('a' * 20000), isNull);
    });

    test('rejects more than 20 000 characters', () {
      expect(NoteValidator.validateContent('a' * 20001), isNotNull);
    });
  });

  test('canSave needs a valid title and valid content', () {
    expect(NoteValidator.canSave(title: 'Intro', content: ''), isTrue);
    expect(NoteValidator.canSave(title: ' ', content: 'text'), isFalse);
    expect(
      NoteValidator.canSave(title: 'Intro', content: 'a' * 20001),
      isFalse,
    );
  });
}
