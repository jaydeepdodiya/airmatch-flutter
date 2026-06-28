import '../../../../core/error/result.dart';
import '../repositories/chat_repository.dart';

class SendChatMessage {
  SendChatMessage(this._repository);

  final ChatRepository _repository;

  Future<Result<void>> call({
    required String sessionId,
    required String senderId,
    required String body,
  }) =>
      _repository.sendMessage(
        sessionId: sessionId,
        senderId: senderId,
        body: body,
      );
}
