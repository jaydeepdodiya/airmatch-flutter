import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../trips/data/models/trip_model.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';

class ChatSessionModel extends ChatSession {
  const ChatSessionModel({
    required super.id,
    required super.matchRequestId,
    required super.fromTripId,
    required super.toTripId,
    required super.participantIds,
    super.status,
    super.fromTrip,
    super.toTrip,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionModel(
      id: json['id'] as String,
      matchRequestId: json['matchRequestId'] as String,
      fromTripId: json['fromTripId'] as String,
      toTripId: json['toTripId'] as String,
      participantIds: (json['participantIds'] as List<dynamic>)
          .map((item) => item.toString())
          .toList(),
      status: json['status'] as String? ?? 'active',
      fromTrip: json['fromTrip'] != null
          ? TripModel.fromJson(json['fromTrip'] as Map<String, dynamic>)
          : null,
      toTrip: json['toTrip'] != null
          ? TripModel.fromJson(json['toTrip'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'matchRequestId': matchRequestId,
      'fromTripId': fromTripId,
      'toTripId': toTripId,
      'participantIds': participantIds,
      'status': status,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.sessionId,
    required super.senderId,
    required super.body,
    required super.sentAt,
  });

  factory ChatMessageModel.fromFirestore(
    String sessionId,
    String id,
    Map<String, dynamic> data,
  ) {
    final sentAtRaw = data['sentAt'];
    final DateTime sentAt;
    if (sentAtRaw is Timestamp) {
      sentAt = sentAtRaw.toDate();
    } else if (sentAtRaw is String) {
      sentAt = DateTime.parse(sentAtRaw);
    } else {
      sentAt = DateTime.now();
    }

    return ChatMessageModel(
      id: id,
      sessionId: sessionId,
      senderId: data['senderId'] as String,
      body: data['body'] as String,
      sentAt: sentAt,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'senderId': senderId,
      'body': body,
      'sentAt': sentAt.toUtc().toIso8601String(),
    };
  }
}
