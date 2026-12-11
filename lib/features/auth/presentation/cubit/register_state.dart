import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.user,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  final RegisterStatus status;
  final AppUser? user;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  RegisterState copyWith({
    RegisterStatus? status,
    AppUser? user,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) {
    return RegisterState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, fieldErrors];
}
