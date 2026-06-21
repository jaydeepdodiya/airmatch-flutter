import '../entities/match_result.dart';
import '../repositories/trip_repository.dart';

class GetMatches {
  const GetMatches(this._repository);

  final TripRepository _repository;

  Future<List<MatchResult>> call(String tripId) =>
      _repository.getMatches(tripId);
}
