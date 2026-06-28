import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final String sessionId;
  final String senderId;
  final String body;
  final DateTime sentAt;

  bool isMine(String currentUserId) => senderId == currentUserId;

  @override
  List<Object?> get props => [id, sessionId, senderId, body, sentAt];
}
