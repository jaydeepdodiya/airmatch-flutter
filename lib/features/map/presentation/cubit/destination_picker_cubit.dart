import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../config/maps_config.dart';
import '../../../../core/location/location_service.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/places_repository.dart';

part 'destination_picker_state.dart';

class DestinationPickerCubit extends Cubit<DestinationPickerState> {
  DestinationPickerCubit({
    required PlacesRepository placesRepository,
    required LocationService locationService,
  })  : _placesRepository = placesRepository,
        _locationService = locationService,
        super(DestinationPickerState.initial());

  final PlacesRepository _placesRepository;
  final LocationService _locationService;
  Timer? _searchDebounce;

  Future<void> initialize({SelectedDestinationSeed? seed}) async {
    final lat = seed?.lat ?? MapsConfig.defaultLat;
    final lng = seed?.lng ?? MapsConfig.defaultLng;
    final label = seed?.label ??
        await _placesRepository.reverseGeocode(lat: lat, lng: lng);

    emit(
      state.copyWith(
        mapsConfigured: MapsConfig.isConfigured,
        position: LatLng(lat, lng),
        label: label,
        clearError: true,
      ),
    );
  }

  void searchQueryChanged(String query) {
    _searchDebounce?.cancel();
    emit(state.copyWith(searchQuery: query, clearSuggestions: query.length < 3));

    if (query.trim().length < 3) return;

    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      emit(state.copyWith(isSearching: true));
      try {
        final suggestions = await _placesRepository.searchPlaces(query);
        emit(
          state.copyWith(
            suggestions: suggestions,
            isSearching: false,
            clearError: true,
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            isSearching: false,
            errorMessage: error.toString(),
          ),
        );
      }
    });
  }

  Future<void> suggestionSelected(PlaceSuggestion suggestion) async {
    emit(
      state.copyWith(
        isResolvingPlace: true,
        searchQuery: suggestion.description,
        suggestions: const [],
        clearError: true,
      ),
    );

    try {
      final destination =
          await _placesRepository.getPlaceDetails(suggestion.placeId);
      emit(
        state.copyWith(
          position: LatLng(destination.lat, destination.lng),
          label: destination.label,
          isResolvingPlace: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isResolvingPlace: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> mapPositionChanged(LatLng position) async {
    emit(
      state.copyWith(
        position: position,
        isResolvingPlace: true,
        suggestions: const [],
        clearError: true,
      ),
    );

    try {
      final label = await _placesRepository.reverseGeocode(
        lat: position.latitude,
        lng: position.longitude,
      );
      emit(state.copyWith(label: label, isResolvingPlace: false));
    } catch (error) {
      emit(
        state.copyWith(
          isResolvingPlace: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> useCurrentLocation() async {
    emit(state.copyWith(isLoadingLocation: true, clearError: true));

    final position = await _locationService.getCurrentPosition();
    if (position == null) {
      emit(
        state.copyWith(
          isLoadingLocation: false,
          errorMessage: 'Location unavailable',
        ),
      );
      return;
    }

    emit(state.copyWith(isLoadingLocation: false));
    await mapPositionChanged(LatLng(position.latitude, position.longitude));
  }

  void manualDestinationUpdated({
    required String label,
    required double lat,
    required double lng,
  }) {
    emit(
      state.copyWith(
        label: label,
        position: LatLng(lat, lng),
        clearError: true,
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}

class SelectedDestinationSeed {
  const SelectedDestinationSeed({
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;
}
