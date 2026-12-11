import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.errorMessage,
  });

  final LoginStatus status;
  final AppUser? user;
  final String? errorMessage;

  LoginState copyWith({
    LoginStatus? status,
    AppUser? user,
    String? errorMessage,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
