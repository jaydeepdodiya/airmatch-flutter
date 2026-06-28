import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection.dart';
import 'core/push/push_navigation_handler.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/auth_gate_page.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

class AirMatchApp extends StatefulWidget {
  const AirMatchApp({super.key});

  @override
  State<AirMatchApp> createState() => _AirMatchAppState();
}

class _AirMatchAppState extends State<AirMatchApp> {
  @override
  void initState() {
    super.initState();
    configurePushNotifications(navigatorKey: appNavigatorKey);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const AuthStarted()),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == AuthStatus.authenticated,
        listener: (_, _) => syncPushTokenIfAuthenticated(),
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              navigatorKey: appNavigatorKey,
              title: AppStrings.appName,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              home: const AuthGatePage(),
            );
          },
        ),
      ),
    );
  }
}
