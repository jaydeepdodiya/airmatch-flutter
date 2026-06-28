import 'package:flutter/material.dart';

import 'app.dart';
import 'config/api_config.dart';
import 'core/di/injection.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/theme/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ApiConfig.validate();

  var firebaseReady = false;
  try {
    firebaseReady = await FirebaseBootstrap.initialize();
  } catch (_) {
    firebaseReady = false;
  }

  await configureDependencies(firebaseReady: firebaseReady);
  await sl<ThemeCubit>().loadSavedTheme();
  runApp(const AirMatchApp());
}
