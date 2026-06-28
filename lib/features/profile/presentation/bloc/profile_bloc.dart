import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required GetProfile getProfile,
    required UpdateProfile updateProfile,
  })  : _getProfile = getProfile,
        _updateProfile = updateProfile,
        super(const ProfileState()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileOnboardingSubmitted>(_onOnboardingSubmitted);
    on<ProfileUpdateSubmitted>(_onUpdateSubmitted);
  }

  final GetProfile _getProfile;
  final UpdateProfile _updateProfile;

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading, errorMessage: null));

    final result = await _getProfile();
    switch (result) {
      case Success(:final value):
        _emitForProfile(emit, value);
      case Failed(:final failure):
        if (failure is NotFoundFailure) {
          final fallback = _profileFromAuthUser(event.authUser);
          if (fallback != null) {
            emit(
              state.copyWith(
                status: ProfileStatus.needsOnboarding,
                profile: fallback,
                errorMessage: null,
              ),
            );
            return;
          }
        }
        emit(
          state.copyWith(
            status: ProfileStatus.failure,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onOnboardingSubmitted(
    ProfileOnboardingSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state.profile;
    if (current == null) return;

    emit(state.copyWith(isSaving: true, errorMessage: null));

    final result = await _updateProfile(
      current.copyWith(
        displayName: event.displayName,
        languages: event.languages,
        onboardingCompleted: true,
      ),
    );
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            profile: value,
            isSaving: false,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            isSaving: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onUpdateSubmitted(
    ProfileUpdateSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state.profile;
    if (current == null) return;

    emit(state.copyWith(isSaving: true, errorMessage: null));

    final result = await _updateProfile(
      current.copyWith(
        displayName: event.displayName,
        languages: event.languages,
      ),
    );
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            profile: value,
            isSaving: false,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            isSaving: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  void _emitForProfile(Emitter<ProfileState> emit, UserProfile profile) {
    emit(
      state.copyWith(
        status: profile.onboardingCompleted
            ? ProfileStatus.loaded
            : ProfileStatus.needsOnboarding,
        profile: profile,
        errorMessage: null,
      ),
    );
  }

  UserProfile? _profileFromAuthUser(AuthUser? authUser) {
    if (authUser == null) return null;
    return UserProfile(
      uid: authUser.uid,
      displayName: authUser.displayName,
      email: authUser.email,
      photoUrl: authUser.photoUrl,
      emailVerified: authUser.emailVerified,
    );
  }
}
