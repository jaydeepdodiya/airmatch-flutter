import 'package:firebase_messaging/firebase_messaging.dart';

enum PushNotificationType {
  matchRequest,
  matchAccepted,
  matchDeclined,
  chatMessage,
  unknown,
}

class PushNotificationData {
  const PushNotificationData({
    required this.type,
    this.matchRequestId,
    this.sessionId,
  });

  factory PushNotificationData.fromMap(Map<String, dynamic> data) {
    final typeRaw = data['type']?.toString() ?? '';
    final type = switch (typeRaw) {
      'match_request' => PushNotificationType.matchRequest,
      'match_accepted' => PushNotificationType.matchAccepted,
      'match_declined' => PushNotificationType.matchDeclined,
      'chat_message' => PushNotificationType.chatMessage,
      _ => PushNotificationType.unknown,
    };

    return PushNotificationData(
      type: type,
      matchRequestId: data['matchRequestId']?.toString(),
      sessionId: data['sessionId']?.toString(),
    );
  }

  final PushNotificationType type;
  final String? matchRequestId;
  final String? sessionId;
}

PushNotificationData parsePushNotificationData(RemoteMessage message) {
  return PushNotificationData.fromMap(message.data);
}
