part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested({this.authUser});

  final AuthUser? authUser;

  @override
  List<Object?> get props => [authUser];
}

class ProfileOnboardingSubmitted extends ProfileEvent {
  const ProfileOnboardingSubmitted({
    required this.displayName,
    required this.languages,
  });

  final String displayName;
  final List<String> languages;

  @override
  List<Object?> get props => [displayName, languages];
}

class ProfileUpdateSubmitted extends ProfileEvent {
  const ProfileUpdateSubmitted({
    required this.displayName,
    required this.languages,
  });

  final String displayName;
  final List<String> languages;

  @override
  List<Object?> get props => [displayName, languages];
}
