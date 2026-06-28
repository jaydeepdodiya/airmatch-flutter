import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/features/chat/data/models/chat_models.dart';

void main() {
  test('ChatMessageModel parses Firestore timestamp', () {
    final sentAt = DateTime.utc(2026, 6, 20, 14, 30);
    final model = ChatMessageModel.fromFirestore(
      'session-1',
      'msg-1',
      {
        'senderId': 'user-a',
        'body': 'At baggage claim',
        'sentAt': Timestamp.fromDate(sentAt),
      },
    );

    expect(model.sessionId, 'session-1');
    expect(model.body, 'At baggage claim');
    expect(model.sentAt.toUtc(), sentAt);
  });
}
