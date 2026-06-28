import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../home/presentation/pages/authenticated_shell.dart';
import '../../../splash/presentation/pages/splash_page.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../bloc/profile_bloc.dart';
import 'onboarding_page.dart';

class ProfileGatePage extends StatelessWidget {
  const ProfileGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        return switch (state.status) {
          ProfileStatus.initial || ProfileStatus.loading => const SplashPage(),
          ProfileStatus.needsOnboarding => OnboardingPage(
              profile: state.profile!,
            ),
          ProfileStatus.loaded => const AuthenticatedShell(),
          ProfileStatus.failure => AppErrorView(
              message: state.errorMessage ?? AppStrings.failedToLoadProfile,
              onRetry: () {
                final authUser = context.read<AuthBloc>().state.user;
                context.read<ProfileBloc>().add(
                      ProfileLoadRequested(authUser: authUser),
                    );
              },
            ),
        };
      },
    );
  }
}
