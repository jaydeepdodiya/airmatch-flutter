import '../../../../core/error/result.dart';
import '../entities/chat_message.dart';
import '../entities/chat_session.dart';

abstract interface class ChatRepository {
  Future<Result<ChatSession>> getSessionByMatchRequest(String matchRequestId);

  Future<Result<ChatSession>> getSession(String sessionId);

  Future<Result<void>> ensureFirestoreSession(ChatSession session);

  Stream<List<ChatMessage>> watchMessages(String sessionId);

  Future<Result<void>> sendMessage({
    required String sessionId,
    required String senderId,
    required String body,
  });
}
