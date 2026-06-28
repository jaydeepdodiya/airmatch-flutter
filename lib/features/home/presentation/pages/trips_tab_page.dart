import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_transitions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/pages/create_trip_page.dart';
import '../../../trips/presentation/widgets/trip_card.dart';

class TripsTabPage extends StatelessWidget {
  const TripsTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Theme.of(context).colorScheme.surfaceContainerLowest,
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter > 200) return false;
          final s = context.read<TripBloc>().state;
          if (s.hasMore && !s.isLoadingMore) {
            context.read<TripBloc>().add(const TripLoadMoreRequested());
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () async =>
              context.read<TripBloc>().add(const TripListRequested()),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _TripsAppBar(),
              const SliverToBoxAdapter(
                  child: SizedBox(height: AppDimensions.paddingMd)),
              _TripListSliver(),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      floatingActionButton: _NewTripFAB(),
    );
  }
}

class _TripsAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [AppColors.gradientStartDark, AppColors.gradientEndDark]
                : [AppColors.gradientStart, AppColors.gradientEnd],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingLg,
              AppDimensions.paddingMd,
              AppDimensions.paddingLg,
              AppDimensions.paddingXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Trips',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your active airport ride intents',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TripListSliver extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripBloc, TripState>(
      builder: (context, state) {
        if (state.status == TripStatus.loading && state.trips.isEmpty) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => const TripCardShimmer(),
                childCount: 3,
              ),
            ),
          );
        }

        if (state.status == TripStatus.failure && state.trips.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? AppStrings.failedToLoadTrips,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text(AppStrings.retry),
                    onPressed: () => context
                        .read<TripBloc>()
                        .add(const TripListRequested()),
                  ),
                ],
              ),
            ),
          );
        }

        if (state.trips.isEmpty) {
          return SliverFillRemaining(
            child: _EmptyTrips(),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMd),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                if (i == state.trips.length) {
                  return state.isLoadingMore
                      ? const Padding(
                          padding:
                              EdgeInsets.all(AppDimensions.paddingMd),
                          child: Center(
                              child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink();
                }
                return AnimatedListItem(
                  index: i,
                  child: TripCard(trip: state.trips[i], index: i),
                );
              },
              childCount: state.trips.length + 1,
            ),
          ),
        );
      },
    );
  }
}

class _EmptyTrips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.flight_rounded,
                  size: 48, color: Colors.white),
            ),
            const SizedBox(height: AppDimensions.paddingLg),
            Text(
              'No trips yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to create your first airport ride intent and start matching with travelers.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewTripFAB extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () async {
        final created = await Navigator.of(context).push<bool>(
          SlideUpFadeRoute(
            page: BlocProvider.value(
              value: context.read<TripBloc>(),
              child: const CreateTripPage(),
            ),
          ),
        );
        if (created == true && context.mounted) {
          context.read<TripBloc>().add(const TripListRequested());
        }
      },
      icon: const Icon(Icons.add_rounded),
      label: Text(
        AppStrings.newTrip,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    );
  }
}
