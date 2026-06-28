import '../../../../core/error/result.dart';
import '../entities/match_request.dart';
import '../repositories/match_repository.dart';

class SendMatchRequest {
  SendMatchRequest(this._repository);

  final MatchRepository _repository;

  Future<Result<MatchRequest>> call({
    required String fromTripId,
    required String toTripId,
    required double score,
  }) =>
      _repository.sendMatchRequest(
        fromTripId: fromTripId,
        toTripId: toTripId,
        score: score,
      );
}
