import '../../domain/entities/match_result.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_datasource.dart';
import '../models/trip_model.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._remote);

  final TripRemoteDataSource _remote;

  @override
  Future<List<Trip>> getTrips() => _remote.fetchTrips();

  @override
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
    return _remote.createTrip(draft);
  }

  @override
  Future<List<MatchResult>> getMatches(String tripId) =>
      _remote.fetchMatches(tripId);
}
