import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../models/user_profile_model.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._client);

  final DioClient _client;

  Future<UserProfileModel> fetchProfile() async {
    try {
      final data = await _client.get('/api/users/me');
      return UserProfileModel.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<UserProfileModel> saveProfile(UserProfileModel profile) async {
    try {
      final data = await _client.put(
        '/api/users/me',
        data: profile.toUpdateJson(),
      );
      return UserProfileModel.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throwApiException(error);
    }
  }
}
