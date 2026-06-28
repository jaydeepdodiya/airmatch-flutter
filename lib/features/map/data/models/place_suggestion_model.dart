import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/selected_destination.dart';

class PlaceSuggestionModel extends PlaceSuggestion {
  const PlaceSuggestionModel({
    required super.placeId,
    required super.description,
  });

  factory PlaceSuggestionModel.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestionModel(
      placeId: json['place_id'] as String,
      description: json['description'] as String,
    );
  }
}

class SelectedDestinationModel extends SelectedDestination {
  const SelectedDestinationModel({
    required super.label,
    required super.lat,
    required super.lng,
  });

  factory SelectedDestinationModel.fromPlaceDetails(
    Map<String, dynamic> result,
  ) {
    final geometry = result['geometry'] as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;
    final name = result['name'] as String?;
    final formatted = result['formatted_address'] as String?;

    return SelectedDestinationModel(
      label: name ?? formatted ?? 'Selected destination',
      lat: (location['lat'] as num).toDouble(),
      lng: (location['lng'] as num).toDouble(),
    );
  }
}
