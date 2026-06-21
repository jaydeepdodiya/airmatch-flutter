import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class GetTrips {
  const GetTrips(this._repository);

  final TripRepository _repository;

  Future<List<Trip>> call() => _repository.getTrips();
}
