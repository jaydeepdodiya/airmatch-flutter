import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../domain/entities/match_request.dart';
import '../models/match_request_model.dart';

class MatchRemoteDataSource {
  MatchRemoteDataSource(this._client);

  final DioClient _client;

  Future<List<MatchRequestModel>> fetchMatchRequests({
    MatchRequestStatus? status,
  }) async {
    try {
      final query = status == null ? null : _statusToQuery(status);
      final data = await _client.get(
        '/api/matches',
        queryParameters: query == null ? null : {'status': query},
      );
      final list = data['matchRequests'] as List<dynamic>? ?? [];
      return list
          .map(
            (item) => MatchRequestModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<MatchRequestModel> fetchMatchRequest(String id) async {
    try {
      final data = await _client.get('/api/matches/$id');
      return MatchRequestModel.fromJson(
        data['matchRequest'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<MatchRequestModel> sendMatchRequest({
    required String fromTripId,
    required String toTripId,
    required double score,
  }) async {
    try {
      final data = await _client.post(
        '/api/matches/request',
        data: {
          'fromTripId': fromTripId,
          'toTripId': toTripId,
          'score': score,
        },
      );
      return MatchRequestModel.fromJson(
        data['matchRequest'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<MatchRequestModel> respondToMatchRequest({
    required String id,
    required bool accept,
  }) async {
    try {
      final data = await _client.put(
        '/api/matches/$id/respond',
        data: {'action': accept ? 'accept' : 'decline'},
      );
      return MatchRequestModel.fromJson(
        data['matchRequest'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  String _statusToQuery(MatchRequestStatus status) {
    return switch (status) {
      MatchRequestStatus.pending => 'pending',
      MatchRequestStatus.accepted => 'accepted',
      MatchRequestStatus.declined => 'declined',
    };
  }
}
