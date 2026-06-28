import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/get_chat_session.dart';
import '../../domain/usecases/send_chat_message.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required GetChatSession getChatSession,
    required SendChatMessage sendChatMessage,
    required ChatRepository repository,
  })  : _getChatSession = getChatSession,
        _sendChatMessage = sendChatMessage,
        _repository = repository,
        super(const ChatState()) {
    on<ChatStarted>(_onStarted);
    on<ChatMessageSubmitted>(_onMessageSubmitted);
    on<_ChatMessagesUpdated>(_onMessagesUpdated);
    on<_ChatMessagesErrored>(_onMessagesErrored);
  }

  final GetChatSession _getChatSession;
  final SendChatMessage _sendChatMessage;
  final ChatRepository _repository;
  StreamSubscription<List<ChatMessage>>? _messagesSubscription;

  Future<void> _onStarted(ChatStarted event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: ChatStatus.loading, errorMessage: null));

    final Result<ChatSession> sessionResult = event.sessionId != null
        ? await _getChatSession.byId(event.sessionId!)
        : await _getChatSession.byMatchRequest(event.matchRequestId!);

    switch (sessionResult) {
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: ChatStatus.failure,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
        return;
      case Success(:final value):
        final ensureResult = await _repository.ensureFirestoreSession(value);
        if (ensureResult case Failed(:final failure)) {
          emit(
            state.copyWith(
              status: ChatStatus.failure,
              errorMessage: mapFailureToMessage(failure),
            ),
          );
          return;
        }

        await _messagesSubscription?.cancel();
        _messagesSubscription = _repository.watchMessages(value.id).listen(
              (messages) => add(_ChatMessagesUpdated(messages)),
              onError: (Object error) =>
                  add(_ChatMessagesErrored(mapExceptionToFailure(error))),
            );

        emit(
          state.copyWith(
            status: ChatStatus.loaded,
            session: value,
            currentUserId: event.currentUserId,
          ),
        );
    }
  }

  Future<void> _onMessageSubmitted(
    ChatMessageSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    final session = state.session;
    final userId = state.currentUserId;
    if (session == null || userId == null || event.body.trim().isEmpty) return;

    emit(state.copyWith(isSending: true, errorMessage: null));

    final result = await _sendChatMessage(
      sessionId: session.id,
      senderId: userId,
      body: event.body.trim(),
    );
    switch (result) {
      case Success():
        emit(state.copyWith(isSending: false));
      case Failed(:final failure):
        emit(
          state.copyWith(
            isSending: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  void _onMessagesUpdated(_ChatMessagesUpdated event, Emitter<ChatState> emit) {
    emit(
      state.copyWith(
        messages: event.messages,
        status: ChatStatus.loaded,
      ),
    );
  }

  void _onMessagesErrored(_ChatMessagesErrored event, Emitter<ChatState> emit) {
    emit(
      state.copyWith(
        errorMessage: mapFailureToMessage(event.failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}

class _ChatMessagesUpdated extends ChatEvent {
  const _ChatMessagesUpdated(this.messages);

  final List<ChatMessage> messages;

  @override
  List<Object?> get props => [messages];
}

class _ChatMessagesErrored extends ChatEvent {
  const _ChatMessagesErrored(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
