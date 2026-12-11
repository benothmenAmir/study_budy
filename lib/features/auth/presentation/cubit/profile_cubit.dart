import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/sign_out.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/update_display_name.dart';
import 'package:study_budy_exam/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._watchAuthState, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final WatchAuthState _watchAuthState;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  Future<void> load() async {
    emit(const ProfileState(status: ProfileStatus.loading));
    try {
      final user = await _watchAuthState().first;
      if (isClosed) return;
      if (user == null) {
        emit(
          const ProfileState(
            status: ProfileStatus.failure,
            errorMessage: 'You need to sign in again.',
          ),
        );
        return;
      }
      emit(ProfileState(status: ProfileStatus.success, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> saveDisplayName({required String displayName}) async {
    final current = state.user;
    if (current == null) return;
    emit(const ProfileState(status: ProfileStatus.loading));
    try {
      final user = await _updateDisplayName(displayName: displayName);
      if (isClosed) return;
      emit(ProfileState(status: ProfileStatus.saved, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          user: current,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> signOut() async {
    emit(ProfileState(status: ProfileStatus.loading, user: state.user));
    try {
      await _signOut();
      if (isClosed) return;
      emit(const ProfileState(status: ProfileStatus.signedOut));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          user: state.user,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
