import '../entities/match_result.dart';
import '../entities/trip.dart';

abstract class TripRepository {
  Future<List<Trip>> getTrips();

  Future<Trip> createTrip({
    required String airportIata,
    String? terminal,
    required DateTime arrivalAt,
    required String destinationLabel,
    required double destinationLat,
    required double destinationLng,
    required int partySize,
    required String luggage,
    required String vehiclePref,
  });

  Future<List<MatchResult>> getMatches(String tripId);
}
