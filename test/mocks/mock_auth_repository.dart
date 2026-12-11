import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';
import 'package:study_budy_exam/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const tUser = AppUser(
  id: 'user-123',
  email: 'maya.lin@university.edu',
  displayName: 'Maya Lin',
);
