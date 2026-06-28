import '../../../../core/error/result.dart';
import '../entities/match_request.dart';
import '../repositories/match_repository.dart';

class RespondToMatchRequest {
  RespondToMatchRequest(this._repository);

  final MatchRepository _repository;

  Future<Result<MatchRequest>> call({
    required String id,
    required bool accept,
  }) =>
      _repository.respondToMatchRequest(id: id, accept: accept);
}
