import '../../../../core/error/result.dart';
import '../entities/match_request.dart';

abstract interface class MatchRepository {
  Future<Result<List<MatchRequest>>> getMatchRequests({
    MatchRequestStatus? status,
  });

  Future<Result<MatchRequest>> getMatchRequest(String id);

  Future<Result<MatchRequest>> sendMatchRequest({
    required String fromTripId,
    required String toTripId,
    required double score,
  });

  Future<Result<MatchRequest>> respondToMatchRequest({
    required String id,
    required bool accept,
  });
}
