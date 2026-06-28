import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../models/match_model.dart';
import '../models/trip_model.dart';

abstract class TripRemoteDataSource {
  Future<TripPageModel> fetchTrips({int page = 1, int limit = 20});
  Future<TripModel> createTrip(TripModel trip);
  Future<List<MatchModel>> fetchMatches(String tripId);
}

class TripPageModel {
  const TripPageModel({
    required this.trips,
    required this.page,
    required this.total,
    required this.hasMore,
  });

  factory TripPageModel.fromJson(Map<String, dynamic> json) {
    final list = json['trips'] as List<dynamic>? ?? [];
    return TripPageModel(
      trips: list
          .map((item) => TripModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      total: json['total'] as int? ?? list.length,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }

  final List<TripModel> trips;
  final int page;
  final int total;
  final bool hasMore;
}

class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  TripRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<TripPageModel> fetchTrips({int page = 1, int limit = 20}) async {
    try {
      final data = await _client.get(
        '/api/trips',
        queryParameters: {'page': page, 'limit': limit},
      );
      return TripPageModel.fromJson(data);
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  @override
  Future<TripModel> createTrip(TripModel trip) async {
    try {
      final data = await _client.post('/api/trips', data: trip.toCreateJson());
      return TripModel.fromJson(data['trip'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  @override
  Future<List<MatchModel>> fetchMatches(String tripId) async {
    try {
      final data = await _client.get('/api/trips/$tripId/matches');
      final list = data['matches'] as List<dynamic>? ?? [];
      return list
          .map((item) => MatchModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throwApiException(error);
    }
  }
}
