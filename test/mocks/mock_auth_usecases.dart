import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/send_password_reset.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_in.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_out.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/update_display_name.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/register.dart';

class MockSignIn extends Mock implements SignIn {}

class MockRegister extends Mock implements Register {}

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

class MockSignOut extends Mock implements SignOut {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockWatchAuthState extends Mock implements WatchAuthState {}
