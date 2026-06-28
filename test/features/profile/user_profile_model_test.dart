import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/features/profile/data/models/user_profile_model.dart';

void main() {
  test('UserProfileModel parses backend JSON', () {
    final model = UserProfileModel.fromJson({
      'uid': 'uid-1',
      'displayName': 'Jay',
      'email': 'jay@airmatch.dev',
      'photoUrl': 'https://example.com/photo.jpg',
      'emailVerified': true,
      'languages': ['English', 'Hindi'],
      'onboardingCompleted': true,
      'trustScore': 0.8,
    });

    expect(model.uid, 'uid-1');
    expect(model.displayName, 'Jay');
    expect(model.languages, ['English', 'Hindi']);
    expect(model.onboardingCompleted, isTrue);
    expect(model.trustScore, 0.8);
  });

  test('UserProfileModel toUpdateJson includes onboarding flag', () {
    const model = UserProfileModel(
      uid: 'uid-1',
      displayName: 'Jay',
      email: 'jay@airmatch.dev',
      languages: ['English'],
      onboardingCompleted: true,
    );

    final json = model.toUpdateJson();
    expect(json['onboardingCompleted'], isTrue);
    expect(json['languages'], ['English']);
  });
}
