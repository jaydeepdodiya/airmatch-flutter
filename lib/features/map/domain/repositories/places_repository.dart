import '../entities/place_suggestion.dart';
import '../entities/selected_destination.dart';

abstract interface class PlacesRepository {
  Future<List<PlaceSuggestion>> searchPlaces(String query);

  Future<SelectedDestination> getPlaceDetails(String placeId);

  Future<String> reverseGeocode({
    required double lat,
    required double lng,
  });
}
