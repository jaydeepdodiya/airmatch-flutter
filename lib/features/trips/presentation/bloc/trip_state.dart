part of 'trip_bloc.dart';

enum TripStatus { initial, loading, success, failure }

class TripState extends Equatable {
  const TripState({
    this.status = TripStatus.initial,
    this.trips = const [],
    this.matches = const [],
    this.isSubmitting = false,
    this.matchesLoading = false,
    this.isLoadingMore = false,
    this.currentPage = 0,
    this.hasMore = false,
    this.totalTrips = 0,
    this.errorMessage,
  });

  final TripStatus status;
  final List<Trip> trips;
  final List<MatchResult> matches;
  final bool isSubmitting;
  final bool matchesLoading;
  final bool isLoadingMore;
  final int currentPage;
  final bool hasMore;
  final int totalTrips;
  final String? errorMessage;

  TripState copyWith({
    TripStatus? status,
    List<Trip>? trips,
    List<MatchResult>? matches,
    bool? isSubmitting,
    bool? matchesLoading,
    bool? isLoadingMore,
    int? currentPage,
    bool? hasMore,
    int? totalTrips,
    String? errorMessage,
  }) {
    return TripState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      matches: matches ?? this.matches,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      matchesLoading: matchesLoading ?? this.matchesLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      totalTrips: totalTrips ?? this.totalTrips,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        trips,
        matches,
        isSubmitting,
        matchesLoading,
        isLoadingMore,
        currentPage,
        hasMore,
        totalTrips,
        errorMessage,
      ];
}
