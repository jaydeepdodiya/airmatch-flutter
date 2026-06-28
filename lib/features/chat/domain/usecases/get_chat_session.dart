import '../../../../core/error/result.dart';
import '../entities/chat_session.dart';
import '../repositories/chat_repository.dart';

class GetChatSession {
  GetChatSession(this._repository);

  final ChatRepository _repository;

  Future<Result<ChatSession>> byMatchRequest(String matchRequestId) =>
      _repository.getSessionByMatchRequest(matchRequestId);

  Future<Result<ChatSession>> byId(String sessionId) =>
      _repository.getSession(sessionId);
}
