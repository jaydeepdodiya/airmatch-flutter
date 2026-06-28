import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../config/env_config.dart';
import '../../firebase_options.dart';

class FirebaseBootstrap {
  static const int authEmulatorPort = 9099;

  static Future<bool> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      return false;
    }

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (EnvConfig.useAuthEmulator) {
      await FirebaseAuth.instance.useAuthEmulator(
        _authEmulatorHost(),
        authEmulatorPort,
      );
    }

    return true;
  }

  static String _authEmulatorHost() {
    if (kIsWeb) return 'localhost';
    if (Platform.isAndroid) return '10.0.2.2';
    return 'localhost';
  }
}
