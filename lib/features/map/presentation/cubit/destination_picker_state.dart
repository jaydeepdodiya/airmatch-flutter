part of 'destination_picker_cubit.dart';

class DestinationPickerState extends Equatable {
  const DestinationPickerState({
    required this.mapsConfigured,
    this.position,
    this.label = '',
    this.searchQuery = '',
    this.suggestions = const [],
    this.isSearching = false,
    this.isResolvingPlace = false,
    this.isLoadingLocation = false,
    this.errorMessage,
  });

  factory DestinationPickerState.initial() {
    return const DestinationPickerState(mapsConfigured: false);
  }

  final bool mapsConfigured;
  final LatLng? position;
  final String label;
  final String searchQuery;
  final List<PlaceSuggestion> suggestions;
  final bool isSearching;
  final bool isResolvingPlace;
  final bool isLoadingLocation;
  final String? errorMessage;

  bool get hasSelection =>
      position != null && label.trim().isNotEmpty;

  DestinationPickerState copyWith({
    bool? mapsConfigured,
    LatLng? position,
    String? label,
    String? searchQuery,
    List<PlaceSuggestion>? suggestions,
    bool? isSearching,
    bool? isResolvingPlace,
    bool? isLoadingLocation,
    String? errorMessage,
    bool clearError = false,
    bool clearSuggestions = false,
  }) {
    return DestinationPickerState(
      mapsConfigured: mapsConfigured ?? this.mapsConfigured,
      position: position ?? this.position,
      label: label ?? this.label,
      searchQuery: searchQuery ?? this.searchQuery,
      suggestions: clearSuggestions ? const [] : suggestions ?? this.suggestions,
      isSearching: isSearching ?? this.isSearching,
      isResolvingPlace: isResolvingPlace ?? this.isResolvingPlace,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        mapsConfigured,
        position,
        label,
        searchQuery,
        suggestions,
        isSearching,
        isResolvingPlace,
        isLoadingLocation,
        errorMessage,
      ];
}
