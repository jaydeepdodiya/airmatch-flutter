import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/notifications/data/datasources/push_remote_datasource.dart';
import 'firebase_messaging_background.dart';

typedef PushNotificationTapHandler = void Function(RemoteMessage message);
typedef PushForegroundMessageHandler = void Function(RemoteMessage message);

class PushNotificationService {
  PushNotificationService({
    required FirebaseMessaging messaging,
    required PushTokenRemoteDataSource tokenRemote,
  })  : _messaging = messaging,
        _tokenRemote = tokenRemote;

  final FirebaseMessaging _messaging;
  final PushTokenRemoteDataSource _tokenRemote;

  PushNotificationTapHandler? onNotificationTap;
  PushForegroundMessageHandler? onForegroundMessage;

  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await _requestPermission();

    _tokenRefreshSubscription =
        _messaging.onTokenRefresh.listen(_syncTokenToBackend);

    FirebaseMessaging.onMessage.listen((message) {
      onForegroundMessage?.call(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onNotificationTap?.call(message);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      onNotificationTap?.call(initialMessage);
    }
  }

  Future<void> registerCurrentDevice() async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _syncTokenToBackend(token);
    }
  }

  Future<void> _requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _syncTokenToBackend(String token) async {
    try {
      await _tokenRemote.saveToken(token);
    } catch (error) {
      debugPrint('FCM token sync failed: $error');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
  }
}
