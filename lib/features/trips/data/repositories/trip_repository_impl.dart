import '../../../../core/error/result.dart';
import '../../../../core/error/result_guard.dart';
import '../../domain/entities/match_result.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_page.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_datasource.dart';
import '../models/trip_model.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._remote);

  final TripRemoteDataSource _remote;

  @override
  Future<Result<TripPage>> getTrips({int page = 1, int limit = 20}) {
    return runGuarded(() async {
      final result = await _remote.fetchTrips(page: page, limit: limit);
      return TripPage(
        trips: result.trips,
        page: result.page,
        total: result.total,
        hasMore: result.hasMore,
      );
    });
  }

  @override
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
  }) {
    final draft = TripModel(
      id: '',
      airportIata: airportIata,
      terminal: terminal,
      arrivalAt: arrivalAt,
      destinationLabel: destinationLabel,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      partySize: partySize,
      luggage: luggage,
      vehiclePref: vehiclePref,
      status: 'SEARCHING',
    );
    return runGuarded(() => _remote.createTrip(draft));
  }

  @override
  Future<Result<List<MatchResult>>> getMatches(String tripId) {
    return runGuarded(() => _remote.fetchMatches(tripId));
  }
}
