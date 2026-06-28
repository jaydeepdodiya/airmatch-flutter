import '../../../../core/error/result.dart';
import '../entities/match_result.dart';
import '../entities/trip.dart';
import '../entities/trip_page.dart';

abstract class TripRepository {
  Future<Result<TripPage>> getTrips({int page = 1, int limit = 20});

  Future<Result<Trip>> createTrip({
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

  Future<Result<List<MatchResult>>> getMatches(String tripId);
}
