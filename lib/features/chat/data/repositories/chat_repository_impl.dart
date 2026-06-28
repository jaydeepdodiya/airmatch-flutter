import '../../../../core/error/result.dart';
import '../../../../core/error/result_guard.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../../notifications/data/datasources/push_remote_datasource.dart';
import '../datasources/chat_datasources.dart';
import '../models/chat_models.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required ChatRemoteDataSource remote,
    required FirestoreChatDataSource firestore,
    required ChatNotifyRemoteDataSource notifyRemote,
  })  : _remote = remote,
        _firestore = firestore,
        _notifyRemote = notifyRemote;

  final ChatRemoteDataSource _remote;
  final FirestoreChatDataSource _firestore;
  final ChatNotifyRemoteDataSource _notifyRemote;

  @override
  Future<Result<ChatSession>> getSessionByMatchRequest(String matchRequestId) {
    return runGuarded(() => _remote.fetchSessionByMatchRequest(matchRequestId));
  }

  @override
  Future<Result<ChatSession>> getSession(String sessionId) {
    return runGuarded(() => _remote.fetchSession(sessionId));
  }

  @override
  Future<Result<void>> ensureFirestoreSession(ChatSession session) {
    return runGuarded(() async {
      final model = ChatSessionModel(
        id: session.id,
        matchRequestId: session.matchRequestId,
        fromTripId: session.fromTripId,
        toTripId: session.toTripId,
        participantIds: session.participantIds,
        status: session.status,
      );

      try {
        await _remote.ensureFirestoreViaApi(session.id);
      } catch (_) {
        // Backend may not have Firebase Admin in local dev — client merge is fallback.
      }

      await _firestore.ensureSessionDocument(model);
    });
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String sessionId) =>
      _firestore.watchMessages(sessionId);

  @override
  Future<Result<void>> sendMessage({
    required String sessionId,
    required String senderId,
    required String body,
  }) {
    return runGuarded(() async {
      await _firestore.sendMessage(
        sessionId: sessionId,
        senderId: senderId,
        body: body,
      );

      try {
        await _notifyRemote.notifyNewMessage(
          sessionId: sessionId,
          preview: body.trim(),
        );
      } catch (_) {
        // Push is best-effort; chat still works via Firestore.
      }
    });
  }
}
