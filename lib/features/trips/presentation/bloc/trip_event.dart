part of 'trip_bloc.dart';

sealed class TripEvent extends Equatable {
  const TripEvent();

  @override
  List<Object?> get props => [];
}

final class TripListRequested extends TripEvent {
  const TripListRequested();
}

final class TripLoadMoreRequested extends TripEvent {
  const TripLoadMoreRequested();
}

final class TripCreateSubmitted extends TripEvent {
  const TripCreateSubmitted({
    required this.airportIata,
    this.terminal,
    required this.arrivalAt,
    required this.destinationLabel,
    required this.destinationLat,
    required this.destinationLng,
    required this.partySize,
    required this.luggage,
    required this.vehiclePref,
  });

  final String airportIata;
  final String? terminal;
  final DateTime arrivalAt;
  final String destinationLabel;
  final double destinationLat;
  final double destinationLng;
  final int partySize;
  final String luggage;
  final String vehiclePref;

  @override
  List<Object?> get props => [
    airportIata,
    terminal,
    arrivalAt,
    destinationLabel,
    destinationLat,
    destinationLng,
    partySize,
    luggage,
    vehiclePref,
  ];
}

final class TripMatchesRequested extends TripEvent {
  const TripMatchesRequested(this.tripId);

  final String tripId;

  @override
  List<Object?> get props => [tripId];
}
