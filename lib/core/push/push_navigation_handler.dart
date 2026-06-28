import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/matches/presentation/bloc/match_bloc.dart';
import '../../features/matches/presentation/pages/matches_page.dart';
import '../di/injection.dart';
import 'push_notification_data.dart';
import 'push_notification_service.dart';

class PushNavigationHandler {
  PushNavigationHandler(this.navigatorKey);

  final GlobalKey<NavigatorState> navigatorKey;

  void handle(PushNotificationData data) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    final context = navigatorKey.currentContext;

    switch (data.type) {
      case PushNotificationType.matchRequest:
      case PushNotificationType.matchAccepted:
      case PushNotificationType.matchDeclined:
        final matchBloc = _tryReadMatchBloc(context);
        navigator.push(MatchesPage.route(matchBloc: matchBloc));
      case PushNotificationType.chatMessage:
        if (data.sessionId == null) return;
        final userId = context?.read<AuthBloc>().state.user?.uid;
        if (userId == null) return;
        navigator.push(
          ChatPage.route(
            sessionId: data.sessionId,
            currentUserId: userId,
          ),
        );
      case PushNotificationType.unknown:
        break;
    }
  }

  MatchBloc? _tryReadMatchBloc(BuildContext? context) {
    if (context == null) return null;
    try {
      return context.read<MatchBloc>();
    } catch (_) {
      return null;
    }
  }
}

Future<void> configurePushNotifications({
  required GlobalKey<NavigatorState> navigatorKey,
}) async {
  if (!sl.isRegistered<PushNotificationService>()) return;

  final pushService = sl<PushNotificationService>();
  final navigationHandler = PushNavigationHandler(navigatorKey);

  pushService.onNotificationTap = (message) {
    navigationHandler.handle(parsePushNotificationData(message));
  };

  pushService.onForegroundMessage = (message) {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    final notification = message.notification;
    if (notification == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${notification.title}: ${notification.body}'),
        duration: const Duration(seconds: 4),
      ),
    );
  };

  await pushService.initialize();
}

Future<void> syncPushTokenIfAuthenticated() async {
  if (!sl.isRegistered<PushNotificationService>()) return;
  await sl<PushNotificationService>().registerCurrentDevice();
}
