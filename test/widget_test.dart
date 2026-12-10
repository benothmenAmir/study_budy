import 'package:flutter_test/flutter_test.dart';

import 'package:study_budy_exam/app.dart';

void main() {
  testWidgets('renders the login placeholder route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('This is the Login screen'), findsOneWidget);
  });
}
