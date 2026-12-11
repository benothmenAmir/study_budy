import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/auth/data/models/app_user_model.dart';

void main() {
  test('maps a Firestore document to an entity', () {
    final model = AppUserModel.fromMap('user-123', {
      'email': 'maya.lin@university.edu',
      'displayName': 'Maya Lin',
    });

    expect(
      model.toEntity(),
      const AppUserModel(
        id: 'user-123',
        email: 'maya.lin@university.edu',
        displayName: 'Maya Lin',
      ).toEntity(),
    );
  });

  test('writes the Firestore field names from the spec', () {
    const model = AppUserModel(
      id: 'user-123',
      email: 'maya.lin@university.edu',
      displayName: 'Maya Lin',
      createdAt: 'server-timestamp',
    );

    expect(model.toMap(), {
      'displayName': 'Maya Lin',
      'email': 'maya.lin@university.edu',
      'createdAt': 'server-timestamp',
    });
  });
}
