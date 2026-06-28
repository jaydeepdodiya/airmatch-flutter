import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_session.dart';
import '../models/chat_models.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(this._client);

  final DioClient _client;

  Future<ChatSessionModel> fetchSessionByMatchRequest(
    String matchRequestId,
  ) async {
    try {
      final data = await _client.get(
        '/api/chat/sessions/by-match/$matchRequestId',
      );
      return ChatSessionModel.fromJson(
        data['session'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<ChatSessionModel> fetchSession(String sessionId) async {
    try {
      final data = await _client.get('/api/chat/sessions/$sessionId');
      return ChatSessionModel.fromJson(
        data['session'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throwApiException(error);
    }
  }

  Future<void> ensureFirestoreViaApi(String sessionId) async {
    try {
      await _client.post('/api/chat/sessions/$sessionId/ensure-firestore');
    } on DioException catch (error) {
      throwApiException(error);
    }
  }
}

class FirestoreChatDataSource {
  FirestoreChatDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> ensureSessionDocument(ChatSessionModel session) async {
    await _firestore
        .collection('chatSessions')
        .doc(session.id)
        .set(session.toFirestoreMap(), SetOptions(merge: true));
  }

  Stream<List<ChatMessage>> watchMessages(String sessionId) {
    return _firestore
        .collection('chatSessions')
        .doc(sessionId)
        .collection('messages')
        .orderBy('sentAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => ChatMessageModel.fromFirestore(
                  sessionId,
                  doc.id,
                  doc.data(),
                ),
              )
              .toList(),
        );
  }

  Future<void> sendMessage({
    required String sessionId,
    required String senderId,
    required String body,
  }) async {
    await _firestore
        .collection('chatSessions')
        .doc(sessionId)
        .collection('messages')
        .add({
      'senderId': senderId,
      'body': body.trim(),
      'sentAt': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('chatSessions').doc(sessionId).set(
      {'updatedAt': DateTime.now().toUtc().toIso8601String()},
      SetOptions(merge: true),
    );
  }
}
