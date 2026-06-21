part of 'trip_bloc.dart';

enum TripStatus { initial, loading, success, failure }

class TripState extends Equatable {
  const TripState({
    this.status = TripStatus.initial,
    this.trips = const [],
    this.matches = const [],
    this.isSubmitting = false,
    this.matchesLoading = false,
    this.errorMessage,
  });

  final TripStatus status;
  final List<Trip> trips;
  final List<MatchResult> matches;
  final bool isSubmitting;
  final bool matchesLoading;
  final String? errorMessage;

  TripState copyWith({
    TripStatus? status,
    List<Trip>? trips,
    List<MatchResult>? matches,
    bool? isSubmitting,
    bool? matchesLoading,
    String? errorMessage,
  }) {
    return TripState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      matches: matches ?? this.matches,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      matchesLoading: matchesLoading ?? this.matchesLoading,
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
    errorMessage,
  ];
}
