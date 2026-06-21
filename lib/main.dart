import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    firebaseReady = await FirebaseBootstrap.initialize();
  } catch (_) {
    firebaseReady = false;
  }

  await configureDependencies(firebaseReady: firebaseReady);
  runApp(const AirMatchApp());
}
