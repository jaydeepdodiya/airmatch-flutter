import '../../../../core/error/result.dart';
import '../../../../core/error/result_guard.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<UserProfile>> getProfile() {
    return runGuarded(_remote.fetchProfile);
  }

  @override
  Future<Result<UserProfile>> updateProfile(UserProfile profile) {
    final model = UserProfileModel(
      uid: profile.uid,
      displayName: profile.displayName,
      email: profile.email,
      photoUrl: profile.photoUrl,
      emailVerified: profile.emailVerified,
      languages: profile.languages,
      onboardingCompleted: profile.onboardingCompleted,
      trustScore: profile.trustScore,
    );
    return runGuarded(() => _remote.saveProfile(model));
  }
}
