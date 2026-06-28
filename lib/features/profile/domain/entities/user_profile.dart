import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.emailVerified = false,
    this.languages = const [],
    this.onboardingCompleted = false,
    this.trustScore = 0.5,
  });

  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final bool emailVerified;
  final List<String> languages;
  final bool onboardingCompleted;
  final double trustScore;

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? photoUrl,
    bool? emailVerified,
    List<String>? languages,
    bool? onboardingCompleted,
    double? trustScore,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      languages: languages ?? this.languages,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      trustScore: trustScore ?? this.trustScore,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        displayName,
        email,
        photoUrl,
        emailVerified,
        languages,
        onboardingCompleted,
        trustScore,
      ];
}
