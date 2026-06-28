part of 'profile_bloc.dart';

enum ProfileStatus {
  initial,
  loading,
  needsOnboarding,
  loaded,
  failure,
}

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.isSaving = false,
    this.errorMessage,
  });

  final ProfileStatus status;
  final UserProfile? profile;
  final bool isSaving;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    bool? isSaving,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, isSaving, errorMessage];
}
