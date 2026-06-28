import 'package:airmatch/core/push/push_notification_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PushNotificationData', () {
    test('parses match request payload', () {
      final data = PushNotificationData.fromMap({
        'type': 'match_request',
        'matchRequestId': 'req-1',
      });

      expect(data.type, PushNotificationType.matchRequest);
      expect(data.matchRequestId, 'req-1');
      expect(data.sessionId, isNull);
    });

    test('parses chat message payload', () {
      final data = PushNotificationData.fromMap({
        'type': 'chat_message',
        'sessionId': 'session-1',
        'matchRequestId': 'req-1',
      });

      expect(data.type, PushNotificationType.chatMessage);
      expect(data.sessionId, 'session-1');
    });

    test('unknown type maps to unknown', () {
      final data = PushNotificationData.fromMap({'type': 'other'});

      expect(data.type, PushNotificationType.unknown);
    });
  });
}
