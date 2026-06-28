import '../../../../core/error/result.dart';
import '../entities/match_request.dart';
import '../repositories/match_repository.dart';

class GetMatchRequests {
  const GetMatchRequests(this._repository);

  final MatchRepository _repository;

  Future<Result<List<MatchRequest>>> call({MatchRequestStatus? status}) =>
      _repository.getMatchRequests(status: status);
}
