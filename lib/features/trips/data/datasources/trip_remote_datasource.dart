import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../models/match_model.dart';
import '../models/trip_model.dart';

abstract class TripRemoteDataSource {
  Future<List<TripModel>> fetchTrips();
  Future<TripModel> createTrip(TripModel trip);
  Future<List<MatchModel>> fetchMatches(String tripId);
}

class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  TripRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<TripModel>> fetchTrips() async {
    final data = await _client.get('/api/trips');
    final list = data['trips'] as List<dynamic>? ?? [];
    return list
        .map((item) => TripModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TripModel> createTrip(TripModel trip) async {
    final data = await _client.post('/api/trips', data: trip.toCreateJson());
    return TripModel.fromJson(data['trip'] as Map<String, dynamic>);
  }

  @override
  Future<List<MatchModel>> fetchMatches(String tripId) async {
    final data = await _client.get('/api/trips/$tripId/matches');
    final list = data['matches'] as List<dynamic>? ?? [];
    return list
        .map((item) => MatchModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

String mapDioError(DioException error) {
  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout) {
    return 'Cannot reach API. Is the backend running?';
  }
  final data = error.response?.data;
  if (data is Map && data['error'] != null) {
    return data['error'].toString();
  }
  return error.message ?? 'Something went wrong';
}
