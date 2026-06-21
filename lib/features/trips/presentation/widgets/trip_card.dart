import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/trip.dart';
import '../bloc/trip_bloc.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('MMM d, HH:mm').format(trip.arrivalAt.toLocal());

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text('${trip.airportIata} → ${trip.destinationLabel}'),
        subtitle: Text('$time · ${trip.partySize} passenger(s)'),
        trailing: TextButton(
          onPressed: () {
            context.read<TripBloc>().add(TripMatchesRequested(trip.id));
            _showMatches(context, trip);
          },
          child: const Text('Matches'),
        ),
      ),
    );
  }

  void _showMatches(BuildContext context, Trip trip) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return BlocBuilder<TripBloc, TripState>(
          builder: (context, state) {
            if (state.matchesLoading) {
              return const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (state.matches.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No compatible matches yet. Check back later!'),
              );
            }

            return ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Matches for ${trip.airportIata}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...state.matches.map(
                  (match) => ListTile(
                    title: Text(match.trip.destinationLabel),
                    trailing: Text('${(match.score * 100).round()}%'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
