import '../../../../core/error/result.dart';
import '../../../../core/error/result_guard.dart';
import '../../domain/entities/match_request.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_datasource.dart';

class MatchRepositoryImpl implements MatchRepository {
  MatchRepositoryImpl(this._remote);

  final MatchRemoteDataSource _remote;

  @override
  Future<Result<List<MatchRequest>>> getMatchRequests({
    MatchRequestStatus? status,
  }) {
    return runGuarded(() => _remote.fetchMatchRequests(status: status));
  }

  @override
  Future<Result<MatchRequest>> getMatchRequest(String id) {
    return runGuarded(() => _remote.fetchMatchRequest(id));
  }

  @override
  Future<Result<MatchRequest>> sendMatchRequest({
    required String fromTripId,
    required String toTripId,
    required double score,
  }) {
    return runGuarded(
      () => _remote.sendMatchRequest(
        fromTripId: fromTripId,
        toTripId: toTripId,
        score: score,
      ),
    );
  }

  @override
  Future<Result<MatchRequest>> respondToMatchRequest({
    required String id,
    required bool accept,
  }) {
    return runGuarded(
      () => _remote.respondToMatchRequest(id: id, accept: accept),
    );
  }
}
