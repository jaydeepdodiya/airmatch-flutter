import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../../core/di/injection.dart';
import '../bloc/auth_bloc.dart';
import 'login_page.dart';
import '../../../splash/presentation/pages/splash_page.dart';

class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.unknown) {
          return const SplashPage();
        }

        if (state.status == AuthStatus.authenticated) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
              ),
              BlocProvider(
                create: (_) => sl<TripBloc>()..add(const TripListRequested()),
              ),
            ],
            child: const HomePage(),
          );
        }

        return const LoginPage();
      },
    );
  }
}
