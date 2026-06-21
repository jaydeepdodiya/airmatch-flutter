import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/pages/create_trip_page.dart';
import '../../../trips/presentation/widgets/trip_card.dart';
import '../../../../core/constants/app_strings.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          if (user?.photoUrl != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CircleAvatar(
                backgroundImage: NetworkImage(user!.photoUrl!),
              ),
            ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const CreateTripPage()),
          );
          if (created == true && context.mounted) {
            context.read<TripBloc>().add(const TripListRequested());
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New Trip'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<HomeBloc>().add(const HomeRefreshRequested());
          context.read<TripBloc>().add(const TripListRequested());
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _ApiStatusCard(),
            const SizedBox(height: 24),
            Text(
              'Active Trips',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const _TripListSection(),
          ],
        ),
      ),
    );
  }
}

class _ApiStatusCard extends StatelessWidget {
  const _ApiStatusCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final (icon, color, label) = switch (state.apiStatus) {
          ApiStatus.loading => (
            Icons.sync,
            Colors.orange,
            'Connecting to API...',
          ),
          ApiStatus.connected => (
            Icons.cloud_done,
            Colors.green,
            'API connected (${state.apiService})',
          ),
          ApiStatus.error => (Icons.cloud_off, Colors.red, 'API offline'),
          ApiStatus.initial => (Icons.cloud_queue, Colors.grey, 'Checking API'),
        };

        return Card(
          child: ListTile(
            leading: Icon(icon, color: color),
            title: Text(label),
            subtitle: state.errorMessage != null
                ? Text(state.errorMessage!)
                : const Text('Backend: Node.js Express'),
          ),
        );
      },
    );
  }
}

class _TripListSection extends StatelessWidget {
  const _TripListSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripBloc, TripState>(
      builder: (context, state) {
        if (state.status == TripStatus.loading && state.trips.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == TripStatus.failure && state.trips.isEmpty) {
          return Text(state.errorMessage ?? 'Failed to load trips');
        }

        if (state.trips.isEmpty) {
          return const Text(
            'No trips yet. Tap "New Trip" to create your first airport ride intent.',
          );
        }

        return Column(
          children: state.trips
              .map((trip) => TripCard(trip: trip))
              .toList(),
        );
      },
    );
  }
}
