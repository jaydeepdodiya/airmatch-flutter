import '../../../../core/error/result.dart';
import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class CreateTrip {
  const CreateTrip(this._repository);

  final TripRepository _repository;

  Future<Result<Trip>> call({
    required String airportIata,
    String? terminal,
    required DateTime arrivalAt,
    required String destinationLabel,
    required double destinationLat,
    required double destinationLng,
    required int partySize,
    required String luggage,
    required String vehiclePref,
  }) {
    return _repository.createTrip(
      airportIata: airportIata,
      terminal: terminal,
      arrivalAt: arrivalAt,
      destinationLabel: destinationLabel,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      partySize: partySize,
      luggage: luggage,
      vehiclePref: vehiclePref,
    );
  }
}
