import 'package:equatable/equatable.dart';

class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.airportIata,
    required this.arrivalAt,
    required this.destinationLabel,
    required this.destinationLat,
    required this.destinationLng,
    required this.partySize,
    required this.luggage,
    required this.vehiclePref,
    required this.status,
    this.terminal,
  });

  final String id;
  final String airportIata;
  final String? terminal;
  final DateTime arrivalAt;
  final String destinationLabel;
  final double destinationLat;
  final double destinationLng;
  final int partySize;
  final String luggage;
  final String vehiclePref;
  final String status;

  @override
  List<Object?> get props => [id, airportIata, arrivalAt, destinationLabel];
}
