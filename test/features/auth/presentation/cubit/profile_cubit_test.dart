import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study_budy_exam/core/error/failure.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:study_budy_exam/features/auth/presentation/cubit/profile_state.dart';

import '../../../../mocks/mock_auth_repository.dart';
import '../../../../mocks/mock_auth_usecases.dart';

void main() {
  late MockWatchAuthState watchAuthState;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  setUp(() {
    watchAuthState = MockWatchAuthState();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  ProfileCubit buildCubit() =>
      ProfileCubit(watchAuthState, updateDisplayName, signOut);

  blocTest<ProfileCubit, ProfileState>(
    'emits [loading, success] when the profile is loaded',
    build: () {
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(tUser));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: tUser),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits [loading, failure] when no user is signed in',
    build: () {
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(null));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'You need to sign in again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits [loading, saved] when the display name is updated',
    build: () {
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(tUser));
      when(() => updateDisplayName(displayName: any(named: 'displayName')))
          .thenAnswer((_) async => tUser.copyWith(displayName: 'Maya L.'));
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.saveDisplayName(displayName: 'Maya L.');
    },
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: tUser),
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(
        status: ProfileStatus.saved,
        user: tUser.copyWith(displayName: 'Maya L.'),
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits failure with the previous user when the update fails',
    build: () {
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(tUser));
      when(() => updateDisplayName(displayName: any(named: 'displayName')))
          .thenAnswer(
            (_) async => throw const AuthFailure('No connection. Try again.'),
          );
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.saveDisplayName(displayName: 'Maya L.');
    },
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: tUser),
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(
        status: ProfileStatus.failure,
        user: tUser,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits signedOut after sign out succeeds',
    build: () {
      when(() => watchAuthState()).thenAnswer((_) => Stream.value(tUser));
      when(() => signOut()).thenAnswer((_) async {});
      return buildCubit();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.signOut();
    },
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.success, user: tUser),
      ProfileState(status: ProfileStatus.loading, user: tUser),
      const ProfileState(status: ProfileStatus.signedOut),
    ],
  );
}
