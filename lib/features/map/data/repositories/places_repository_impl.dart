import 'package:geocoding/geocoding.dart';

import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/selected_destination.dart';
import '../../domain/repositories/places_repository.dart';
import '../datasources/places_remote_datasource.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(this._remote);

  final PlacesRemoteDataSource _remote;

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String query) =>
      _remote.autocomplete(query);

  @override
  Future<SelectedDestination> getPlaceDetails(String placeId) =>
      _remote.getPlaceDetails(placeId);

  @override
  Future<String> reverseGeocode({
    required double lat,
    required double lng,
  }) async {
    final placemarks = await placemarkFromCoordinates(lat, lng);
    if (placemarks.isEmpty) {
      return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    }

    final place = placemarks.first;
    final parts = [place.street, place.locality, place.administrativeArea]
        .whereType<String>()
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    }
    return parts.join(', ');
  }
}
