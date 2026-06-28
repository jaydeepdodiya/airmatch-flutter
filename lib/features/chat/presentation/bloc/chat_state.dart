part of 'chat_bloc.dart';

enum ChatStatus { initial, loading, loaded, failure }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.session,
    this.messages = const [],
    this.currentUserId,
    this.isSending = false,
    this.errorMessage,
  });

  final ChatStatus status;
  final ChatSession? session;
  final List<ChatMessage> messages;
  final String? currentUserId;
  final bool isSending;
  final String? errorMessage;

  ChatState copyWith({
    ChatStatus? status,
    ChatSession? session,
    List<ChatMessage>? messages,
    String? currentUserId,
    bool? isSending,
    String? errorMessage,
  }) {
    return ChatState(
      status: status ?? this.status,
      session: session ?? this.session,
      messages: messages ?? this.messages,
      currentUserId: currentUserId ?? this.currentUserId,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        session,
        messages,
        currentUserId,
        isSending,
        errorMessage,
      ];
}
