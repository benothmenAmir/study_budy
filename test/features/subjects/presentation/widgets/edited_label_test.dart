import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/subjects/presentation/widgets/edited_label.dart';

void main() {
  final now = DateTime(2026, 12, 11, 12);

  test('a pending (null) date reads "just now"', () {
    expect(editedLabel(null, now: now), 'Edited just now');
  });

  test('minutes and hours ago', () {
    expect(
      editedLabel(now.subtract(const Duration(seconds: 20)), now: now),
      'Edited just now',
    );
    expect(
      editedLabel(now.subtract(const Duration(minutes: 5)), now: now),
      'Edited 5m ago',
    );
    expect(
      editedLabel(now.subtract(const Duration(hours: 3)), now: now),
      'Edited 3h ago',
    );
  });

  test('yesterday, this year, and older years', () {
    expect(
      editedLabel(DateTime(2026, 12, 10, 8), now: now),
      'Edited yesterday',
    );
    expect(editedLabel(DateTime(2026, 10, 14), now: now), 'Edited 14 Oct');
    expect(editedLabel(DateTime(2025, 3, 2), now: now), 'Edited 2 Mar 2025');
  });
}
