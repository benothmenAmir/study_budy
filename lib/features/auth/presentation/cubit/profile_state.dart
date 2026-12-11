import 'package:equatable/equatable.dart';
import 'package:study_budy_exam/features/auth/domain/entities/app_user.dart';

enum ProfileStatus { initial, loading, success, failure, saved, signedOut }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
