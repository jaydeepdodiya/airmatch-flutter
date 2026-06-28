import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.uid,
    required super.displayName,
    required super.email,
    super.photoUrl,
    super.emailVerified,
    super.languages,
    super.onboardingCompleted,
    super.trustScore,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String? ?? 'Traveler',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      emailVerified: json['emailVerified'] as bool? ?? false,
      languages: (json['languages'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      trustScore: (json['trustScore'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'emailVerified': emailVerified,
      'languages': languages,
      'onboardingCompleted': onboardingCompleted,
    };
  }
}
