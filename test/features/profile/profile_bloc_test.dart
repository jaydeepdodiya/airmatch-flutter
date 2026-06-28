import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/core/error/result.dart';
import 'package:airmatch/features/profile/domain/entities/user_profile.dart';
import 'package:airmatch/features/profile/domain/repositories/profile_repository.dart';
import 'package:airmatch/features/profile/domain/usecases/get_profile.dart';
import 'package:airmatch/features/profile/domain/usecases/update_profile.dart';
import 'package:airmatch/features/profile/presentation/bloc/profile_bloc.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late _MockProfileRepository repository;
  late ProfileBloc bloc;

  const testProfile = UserProfile(
    uid: 'uid-1',
    displayName: 'Jay',
    email: 'jay@airmatch.dev',
    languages: ['English'],
    onboardingCompleted: false,
  );

  setUpAll(() {
    registerFallbackValue(
      const UserProfile(
        uid: 'fallback',
        displayName: 'Fallback',
        email: 'fallback@airmatch.dev',
      ),
    );
  });

  setUp(() {
    repository = _MockProfileRepository();
    bloc = ProfileBloc(
      getProfile: GetProfile(repository),
      updateProfile: UpdateProfile(repository),
    );
  });

  tearDown(() => bloc.close());

  blocTest<ProfileBloc, ProfileState>(
    'emits needsOnboarding when profile is incomplete',
    build: () {
      when(() => repository.getProfile())
          .thenAnswer((_) async => Success(testProfile));
      return bloc;
    },
    act: (bloc) => bloc.add(const ProfileLoadRequested()),
    expect: () => [
      const ProfileState(status: ProfileStatus.loading),
      const ProfileState(
        status: ProfileStatus.needsOnboarding,
        profile: testProfile,
      ),
    ],
  );

  blocTest<ProfileBloc, ProfileState>(
    'emits loaded after onboarding submit',
    build: () {
      when(() => repository.getProfile())
          .thenAnswer((_) async => Success(testProfile));
      when(() => repository.updateProfile(any())).thenAnswer(
        (_) async => Success(testProfile.copyWith(onboardingCompleted: true)),
      );
      return bloc;
    },
    seed: () => const ProfileState(
      status: ProfileStatus.needsOnboarding,
      profile: testProfile,
    ),
    act: (bloc) => bloc.add(
      const ProfileOnboardingSubmitted(
        displayName: 'Jay',
        languages: ['English', 'Hindi'],
      ),
    ),
    expect: () => [
      const ProfileState(
        status: ProfileStatus.needsOnboarding,
        profile: testProfile,
        isSaving: true,
      ),
      ProfileState(
        status: ProfileStatus.loaded,
        profile: testProfile.copyWith(onboardingCompleted: true),
      ),
    ],
  );
}
