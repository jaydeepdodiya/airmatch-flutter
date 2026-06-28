part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  const ChatStarted({
    required this.currentUserId,
    this.sessionId,
    this.matchRequestId,
  }) : assert(
          sessionId != null || matchRequestId != null,
          'Provide sessionId or matchRequestId',
        );

  final String currentUserId;
  final String? sessionId;
  final String? matchRequestId;

  @override
  List<Object?> get props => [currentUserId, sessionId, matchRequestId];
}

class ChatMessageSubmitted extends ChatEvent {
  const ChatMessageSubmitted(this.body);

  final String body;

  @override
  List<Object?> get props => [body];
}
