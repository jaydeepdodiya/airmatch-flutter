import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_error_mapper.dart';

class PushTokenRemoteDataSource {
  PushTokenRemoteDataSource(this._client);

  final DioClient _client;

  Future<void> saveToken(String token) async {
    try {
      await _client.post(
        '/api/users/fcm-token',
        data: {'token': token},
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }
}

class ChatNotifyRemoteDataSource {
  ChatNotifyRemoteDataSource(this._client);

  final DioClient _client;

  Future<void> notifyNewMessage({
    required String sessionId,
    required String preview,
  }) async {
    try {
      await _client.post(
        '/api/chat/sessions/$sessionId/notify',
        data: {'preview': preview},
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }
}
