import 'package:dio/dio.dart';

import '../../../../config/maps_config.dart';
import '../models/place_suggestion_model.dart';

class PlacesRemoteDataSource {
  PlacesRemoteDataSource({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<List<PlaceSuggestionModel>> autocomplete(String query) async {
    if (!MapsConfig.isConfigured || query.trim().length < 3) {
      return [];
    }

    final response = await _dio.get<Map<String, dynamic>>(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json',
      queryParameters: {
        'input': query.trim(),
        'key': MapsConfig.googleMapsApiKey,
        'types': 'geocode',
      },
    );

    final data = response.data;
    if (data?['status'] != 'OK') return [];

    final predictions = data!['predictions'] as List<dynamic>;
    return predictions
        .map((item) => PlaceSuggestionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SelectedDestinationModel> getPlaceDetails(String placeId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://maps.googleapis.com/maps/api/place/details/json',
      queryParameters: {
        'place_id': placeId,
        'fields': 'geometry,name,formatted_address',
        'key': MapsConfig.googleMapsApiKey,
      },
    );

    final data = response.data;
    if (data?['status'] != 'OK') {
      throw Exception('Could not load place details');
    }

    return SelectedDestinationModel.fromPlaceDetails(
      data!['result'] as Map<String, dynamic>,
    );
  }
}
