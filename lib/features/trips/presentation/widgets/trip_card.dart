import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../matches/presentation/bloc/match_bloc.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/match_result.dart';
import '../../domain/entities/trip.dart';
import '../bloc/trip_bloc.dart';

// Airport → destination gradient stops (cycles through accent colors)
const _cardGradients = [
  [Color(0xFF3D5AFE), Color(0xFF5C6BC0)],
  [Color(0xFF00897B), Color(0xFF26A69A)],
  [Color(0xFFE53935), Color(0xFFEF5350)],
  [Color(0xFF7B1FA2), Color(0xFF9C27B0)],
  [Color(0xFF0288D1), Color(0xFF0097A7)],
  [Color(0xFFFF6E40), Color(0xFFFF8A65)],
];

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.index});

  final Trip trip;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = _cardGradients[index % _cardGradients.length];
    final time = DateFormatter.arrival(trip.arrivalAt);
    final isUpcoming = trip.arrivalAt.isAfter(DateTime.now());

    return GestureDetector(
      onTap: () {
        context.read<TripBloc>().add(TripMatchesRequested(trip.id));
        _showMatches(context, trip);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: [
            BoxShadow(
              color: colors[0].withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Gradient header
            Container(
              height: 76,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimensions.radiusLg),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingSm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Airport icon badge
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.flight_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.paddingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          trip.airportIata,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          time,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isUpcoming ? 'Upcoming' : 'Past',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Details section
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 16, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          trip.destinationLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingXs),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.people_rounded,
                        label: AppStrings.passengerCount(trip.partySize),
                        color: colors[0],
                      ),
                      const SizedBox(width: AppDimensions.paddingXs),
                      _InfoChip(
                        icon: Icons.luggage_rounded,
                        label: trip.luggage,
                        color: colors[0],
                      ),
                      if (trip.terminal != null) ...[
                        const SizedBox(width: AppDimensions.paddingXs),
                        _InfoChip(
                          icon: Icons.flight_land_rounded,
                          label: 'T${trip.terminal}',
                          color: colors[0],
                        ),
                      ],
                      const Spacer(),
                      _ViewMatchesButton(colors: colors),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMatches(BuildContext context, Trip sourceTrip) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: context.read<MatchBloc>(),
          child: BlocProvider.value(
            value: context.read<TripBloc>(),
            child: _MatchesBottomSheet(sourceTrip: sourceTrip),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewMatchesButton extends StatelessWidget {
  const _ViewMatchesButton({required this.colors});
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.people_alt_rounded,
              size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            AppStrings.matches,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Matches bottom sheet ─────────────────────────────────────────────────────

class _MatchesBottomSheet extends StatelessWidget {
  const _MatchesBottomSheet({required this.sourceTrip});
  final Trip sourceTrip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      child: BlocBuilder<TripBloc, TripState>(
        builder: (context, tripState) {
          if (tripState.matchesLoading) {
            return const SizedBox(
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (tripState.matches.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingXl),
                  const Icon(Icons.search_off_rounded, size: 48,
                      color: AppColors.primary),
                  const SizedBox(height: AppDimensions.paddingMd),
                  Text(
                    AppStrings.noMatchesYet,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingXl),
                ],
              ),
            );
          }

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.9,
            builder: (_, controller) {
              return Column(
                children: [
                  const SizedBox(height: AppDimensions.paddingMd),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.paddingLg,
                      AppDimensions.paddingMd,
                      AppDimensions.paddingLg,
                      AppDimensions.paddingXs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.matchesFor(sourceTrip.airportIata),
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${tripState.matches.length} found',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<MatchBloc, MatchState>(
                      builder: (context, matchState) {
                        return ListView.separated(
                          controller: controller,
                          padding: const EdgeInsets.all(
                              AppDimensions.paddingMd),
                          itemCount: tripState.matches.length,
                          separatorBuilder: (_, __) => const SizedBox(
                              height: AppDimensions.paddingSm),
                          itemBuilder: (context, i) {
                            final match = tripState.matches[i];
                            final score = (match.score * 100).round();
                            final isHigh = match.score >= 0.65;
                            final scoreColor = isHigh
                                ? AppColors.matchHigh
                                : AppColors.matchLow;
                            final userId = context
                                .read<AuthBloc>()
                                .state
                                .user
                                ?.uid;
                            final alreadyRequested = userId != null &&
                                context.read<MatchBloc>().hasPendingRequest(
                                      fromTripId: sourceTrip.id,
                                      toTripId: match.trip.id,
                                    );

                            return _MatchCard(
                              match: match,
                              score: score,
                              scoreColor: scoreColor,
                              isHigh: isHigh,
                              alreadyRequested: alreadyRequested,
                              isSending: matchState.isSending,
                              onRequest: () {
                                context.read<MatchBloc>().add(
                                      MatchRequestSent(
                                        fromTripId: sourceTrip.id,
                                        toTripId: match.trip.id,
                                        score: match.score,
                                      ),
                                    );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                        AppStrings.matchRequestSent),
                                    backgroundColor: AppColors.matchHigh,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.score,
    required this.scoreColor,
    required this.isHigh,
    required this.alreadyRequested,
    required this.isSending,
    required this.onRequest,
  });

  final MatchResult match;
  final int score;
  final Color scoreColor;
  final bool isHigh;
  final bool alreadyRequested;
  final bool isSending;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: scoreColor.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          // Score circle
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scoreColor.withValues(alpha: 0.1),
              border: Border.all(
                  color: scoreColor.withValues(alpha: 0.4), width: 2),
            ),
            child: Center(
              child: Text(
                '$score%',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scoreColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  match.trip.destinationLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  DateFormatter.arrival(match.trip.arrivalAt),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (alreadyRequested)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                AppStrings.matchRequested,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            )
          else
            GestureDetector(
              onTap: isSending ? null : onRequest,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.gradientEnd],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppStrings.requestMatch,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Shimmer loading ────────────────────────────────────────────────────────────

class TripCardShimmer extends StatelessWidget {
  const TripCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      ),
      child: Column(
        children: [
          ShimmerBox(
            height: 76,
            borderRadius: AppDimensions.radiusLg,
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            child: Column(
              children: [
                const ShimmerBox(height: 16),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ShimmerBox(width: 80, height: 28),
                    const SizedBox(width: 8),
                    ShimmerBox(width: 80, height: 28),
                    const Spacer(),
                    ShimmerBox(width: 100, height: 32),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
