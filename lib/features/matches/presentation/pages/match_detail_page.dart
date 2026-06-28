import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_transitions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/match_request.dart';
import '../bloc/match_bloc.dart';

class MatchDetailPage extends StatelessWidget {
  const MatchDetailPage({super.key, required this.request});

  final MatchRequest request;

  static Future<void> open(
    BuildContext context, {
    required MatchRequest request,
  }) {
    return Navigator.of(context).push(
      SlideUpFadeRoute(
        page: BlocProvider.value(
          value: context.read<MatchBloc>(),
          child: MatchDetailPage(request: request),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.user!.uid;
    final incoming = request.isIncomingFor(userId);
    final canRespond =
        incoming && request.status == MatchRequestStatus.pending;
    final trip = request.counterpartyTripFor(userId);
    final score = (request.score * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isHigh = request.score >= 0.65;
    final scoreColor = isHigh
        ? (isDark ? AppColors.matchHighDark : AppColors.matchHigh)
        : (isDark ? AppColors.matchLowDark : AppColors.matchLow);

    return Scaffold(
      body: BlocConsumer<MatchBloc, MatchState>(
        listenWhen: (prev, curr) =>
            prev.errorMessage != curr.errorMessage &&
            curr.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              _DetailAppBar(
                trip: trip,
                score: score,
                scoreColor: scoreColor,
                isHigh: isHigh,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Direction badge
                      _DirectionBadge(incoming: incoming),
                      const SizedBox(height: AppDimensions.paddingLg),

                      // Trip details card
                      if (trip != null) _TripDetailsCard(trip: trip),
                      const SizedBox(height: AppDimensions.paddingMd),

                      // Status banner
                      _StatusBanner(status: request.status),
                      const SizedBox(height: AppDimensions.paddingLg),

                      // Description
                      Text(
                        incoming
                            ? AppStrings.incomingRequestDetail
                            : AppStrings.outgoingRequestDetail,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingXl),

                      // Actions
                      if (canRespond) ...[
                        AppButton(
                          label: AppStrings.acceptMatch,
                          isLoading: state.isResponding,
                          onPressed: state.isResponding
                              ? null
                              : () => context.read<MatchBloc>().add(
                                    MatchRespondSubmitted(
                                      requestId: request.id,
                                      accept: true,
                                    ),
                                  ),
                        ),
                        const SizedBox(height: AppDimensions.paddingSm),
                        AppButton(
                          label: AppStrings.declineMatch,
                          variant: AppButtonVariant.outlined,
                          isLoading: state.isResponding,
                          onPressed: state.isResponding
                              ? null
                              : () => context.read<MatchBloc>().add(
                                    MatchRespondSubmitted(
                                      requestId: request.id,
                                      accept: false,
                                    ),
                                  ),
                        ),
                      ],
                      if (request.status == MatchRequestStatus.accepted)
                        _ChatButton(
                          onTap: () => _openChat(context, userId),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openChat(BuildContext context, String userId) {
    final sessionId = request.sessionId ?? request.id;
    Navigator.of(context).push(
      ChatPage.route(sessionId: sessionId, currentUserId: userId),
    );
  }
}

// ── Detail app bar with score ─────────────────────────────────────────────────

class _DetailAppBar extends StatelessWidget {
  const _DetailAppBar({
    required this.trip,
    required this.score,
    required this.scoreColor,
    required this.isHigh,
  });

  final Trip? trip;
  final int score;
  final Color scoreColor;
  final bool isHigh;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: isDark
          ? AppColors.gradientStartDark
          : AppColors.gradientStart,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      AppColors.gradientStartDark,
                      AppColors.gradientEndDark,
                    ]
                  : [
                      AppColors.gradientStart,
                      AppColors.gradientEnd,
                    ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingLg,
                64,
                AppDimensions.paddingLg,
                AppDimensions.paddingLg,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.matchDetail,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Score circle
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$score%',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                          Text(
                            'match',
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _DirectionBadge extends StatelessWidget {
  const _DirectionBadge({required this.incoming});
  final bool incoming;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          incoming ? Icons.call_received_rounded : Icons.call_made_rounded,
          size: 14,
          color: cs.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Text(
          incoming
              ? AppStrings.incomingRequest
              : AppStrings.outgoingRequest,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TripDetailsCard extends StatelessWidget {
  const _TripDetailsCard({required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.flight_rounded,
            label: 'Route',
            value: '${trip.airportIata} → ${trip.destinationLabel}',
            iconColor: AppColors.primary,
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppDimensions.paddingSm),
          _DetailRow(
            icon: Icons.schedule_rounded,
            label: 'Arrival',
            value: DateFormatter.full(trip.arrivalAt),
            iconColor: AppColors.accent,
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppDimensions.paddingSm),
          _DetailRow(
            icon: Icons.people_rounded,
            label: 'Party size',
            value: AppStrings.passengerCount(trip.partySize),
            iconColor: AppColors.matchHigh,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: AppDimensions.paddingMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});
  final MatchRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      MatchRequestStatus.pending => (
          AppStrings.statusPending,
          Icons.pending_actions_rounded,
          AppColors.warning,
        ),
      MatchRequestStatus.accepted => (
          AppStrings.statusAccepted,
          Icons.handshake_rounded,
          AppColors.matchHigh,
        ),
      MatchRequestStatus.declined => (
          AppStrings.statusDeclined,
          Icons.cancel_rounded,
          Theme.of(context).colorScheme.error,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppDimensions.paddingMd),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatButton extends StatelessWidget {
  const _ChatButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.gradientStart, AppColors.gradientEnd],
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.chat_bubble_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: AppDimensions.paddingSm),
            Text(
              AppStrings.openChat,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
