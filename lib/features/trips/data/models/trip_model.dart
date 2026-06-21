import '../../domain/entities/trip.dart';

class TripModel extends Trip {
  const TripModel({
    required super.id,
    required super.airportIata,
    required super.arrivalAt,
    required super.destinationLabel,
    required super.destinationLat,
    required super.destinationLng,
    required super.partySize,
    required super.luggage,
    required super.vehiclePref,
    required super.status,
    super.terminal,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'] as String,
      airportIata: json['airportIata'] as String,
      terminal: json['terminal'] as String?,
      arrivalAt: DateTime.parse(json['arrivalAt'] as String),
      destinationLabel: json['destinationLabel'] as String,
      destinationLat: (json['destinationLat'] as num).toDouble(),
      destinationLng: (json['destinationLng'] as num).toDouble(),
      partySize: json['partySize'] as int,
      luggage: json['luggage'] as String,
      vehiclePref: json['vehiclePref'] as String,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'airportIata': airportIata,
      if (terminal != null) 'terminal': terminal,
      'arrivalAt': arrivalAt.toUtc().toIso8601String(),
      'destinationLabel': destinationLabel,
      'destinationLat': destinationLat,
      'destinationLng': destinationLng,
      'partySize': partySize,
      'luggage': luggage,
      'vehiclePref': vehiclePref,
    };
  }
}
