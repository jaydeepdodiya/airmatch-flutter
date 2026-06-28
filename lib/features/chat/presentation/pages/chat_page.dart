import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../domain/entities/chat_message.dart';
import '../bloc/chat_bloc.dart';
import '../constants/chat_constants.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.sessionId,
    this.matchRequestId,
  }) : assert(sessionId != null || matchRequestId != null);

  final String? sessionId;
  final String? matchRequestId;

  /// New [ChatBloc] per session — never share across chats.
  static Route<void> route({
    required String currentUserId,
    String? sessionId,
    String? matchRequestId,
  }) {
    assert(sessionId != null || matchRequestId != null);
    return MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => sl<ChatBloc>()
          ..add(
            ChatStarted(
              currentUserId: currentUserId,
              sessionId: sessionId,
              matchRequestId: matchRequestId,
            ),
          ),
        child: ChatPage(
          sessionId: sessionId,
          matchRequestId: matchRequestId,
        ),
      ),
    );
  }

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthBloc>().state.user!.uid;
    context.read<ChatBloc>().add(
          ChatStarted(
            currentUserId: userId,
            sessionId: widget.sessionId,
            matchRequestId: widget.matchRequestId,
          ),
        );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send([String? body]) {
    final text = body ?? _messageController.text;
    if (text.trim().isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSubmitted(text));
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.chat)),
      body: BlocConsumer<ChatBloc, ChatState>(
        listenWhen: (prev, curr) =>
            prev.messages.length != curr.messages.length ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
          _scrollToBottom();
        },
        builder: (context, state) {
          if (state.status == ChatStatus.loading && state.messages.isEmpty) {
            return const AppLoading(message: AppStrings.loadingChat);
          }

          if (state.status == ChatStatus.failure && state.session == null) {
            return Center(child: Text(state.errorMessage ?? AppStrings.chatUnavailable));
          }

          final userId = state.currentUserId ?? '';

          return Column(
            children: [
              Expanded(
                child: state.messages.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.chatEmptyHint,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppDimensions.paddingMd),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final message = state.messages[index];
                          return _MessageBubble(
                            message: message,
                            isMine: message.isMine(userId),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingMd,
                  vertical: AppDimensions.paddingXs,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ChatConstants.quickReplies.map((reply) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          right: AppDimensions.paddingXs,
                        ),
                        child: ActionChip(
                          label: Text(reply),
                          onPressed: state.isSending ? null : () => _send(reply),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingMd,
                    0,
                    AppDimensions.paddingMd,
                    AppDimensions.paddingMd,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            hintText: AppStrings.chatInputHint,
                            border: const OutlineInputBorder(),
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: state.isSending ? null : _send,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.paddingXs),
                      IconButton.filled(
                        onPressed: state.isSending ? null : () => _send(),
                        icon: state.isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.isMine,
  });

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingSm,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMine ? colorScheme.primaryContainer : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppDimensions.radiusMd),
            topRight: const Radius.circular(AppDimensions.radiusMd),
            bottomLeft: Radius.circular(isMine ? AppDimensions.radiusMd : 4),
            bottomRight: Radius.circular(isMine ? 4 : AppDimensions.radiusMd),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(message.body),
            const SizedBox(height: 4),
            Text(
              DateFormatter.chatTime(message.sentAt),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
