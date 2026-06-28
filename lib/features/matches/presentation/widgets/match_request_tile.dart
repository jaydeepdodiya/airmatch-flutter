import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/match_request.dart';

class MatchRequestTile extends StatelessWidget {
  const MatchRequestTile({
    required this.request,
    required this.currentUserId,
    super.key,
    this.onTap,
  });

  final MatchRequest request;
  final String currentUserId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final incoming = request.isIncomingFor(currentUserId);
    final trip = request.counterpartyTripFor(currentUserId);
    final score = (request.score * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isHigh = request.score >= 0.65;
    final scoreColor = isHigh
        ? (isDark ? AppColors.matchHighDark : AppColors.matchHigh)
        : (isDark ? AppColors.matchLowDark : AppColors.matchLow);
    final cs = Theme.of(context).colorScheme;

    final statusColor = switch (request.status) {
      MatchRequestStatus.pending => AppColors.warning,
      MatchRequestStatus.accepted => AppColors.matchHigh,
      MatchRequestStatus.declined => cs.error,
    };

    final statusLabel = switch (request.status) {
      MatchRequestStatus.pending => AppStrings.statusPending,
      MatchRequestStatus.accepted => 'Accepted',
      MatchRequestStatus.declined => AppStrings.statusDeclined,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top: score + direction + status
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingSm,
              ),
              decoration: BoxDecoration(
                color: scoreColor.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimensions.radiusLg),
                ),
              ),
              child: Row(
                children: [
                  // Score badge
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scoreColor.withValues(alpha: 0.12),
                      border: Border.all(
                        color: scoreColor.withValues(alpha: 0.4),
                        width: 2,
                      ),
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
                        Row(
                          children: [
                            Icon(
                              incoming
                                  ? Icons.call_received_rounded
                                  : Icons.call_made_rounded,
                              size: 13,
                              color: cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              incoming
                                  ? AppStrings.incomingRequest
                                  : AppStrings.outgoingRequest,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Compatibility: $score%',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom: trip details
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              child: Row(
                children: [
                  if (trip != null) ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.flight_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: AppDimensions.paddingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${trip.airportIata} → ${trip.destinationLabel}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            DateFormatter.arrival(trip.arrivalAt),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else
                    Expanded(
                      child: Text(
                        AppStrings.matchRequest,
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: cs.onSurface),
                      ),
                    ),
                  if (onTap != null)
                    Icon(Icons.chevron_right_rounded,
                        color: cs.onSurfaceVariant, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String matchRequestTripSummary(MatchRequest request, String currentUserId) {
  final trip = request.counterpartyTripFor(currentUserId);
  if (trip == null) return AppStrings.matchRequest;
  final time = DateFormatter.arrival(trip.arrivalAt);
  return '${trip.airportIata} → ${trip.destinationLabel} · $time';
}
