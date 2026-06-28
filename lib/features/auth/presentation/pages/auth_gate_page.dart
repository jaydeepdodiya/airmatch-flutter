import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/auth_bloc.dart';
import 'login_page.dart';
import '../../../splash/presentation/pages/splash_page.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/pages/profile_gate_page.dart';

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
          return BlocProvider(
            create: (_) => sl<ProfileBloc>()
              ..add(ProfileLoadRequested(authUser: state.user)),
            child: const ProfileGatePage(),
          );
        }

        return const LoginPage();
      },
    );
  }
}
