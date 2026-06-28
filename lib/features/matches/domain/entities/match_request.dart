import 'package:equatable/equatable.dart';

import '../../../trips/domain/entities/trip.dart';

enum MatchRequestStatus { pending, accepted, declined }

class MatchRequest extends Equatable {
  const MatchRequest({
    required this.id,
    required this.fromTripId,
    required this.toTripId,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.score,
    this.expiresAt,
    this.sessionId,
    this.fromTrip,
    this.toTrip,
  });

  final String id;
  final String fromTripId;
  final String toTripId;
  final String fromUserId;
  final String toUserId;
  final MatchRequestStatus status;
  final double score;
  final DateTime? expiresAt;
  final String? sessionId;
  final Trip? fromTrip;
  final Trip? toTrip;

  bool isIncomingFor(String userId) => toUserId == userId;

  bool isOutgoingFor(String userId) => fromUserId == userId;

  Trip? counterpartyTripFor(String userId) {
    if (isIncomingFor(userId)) return fromTrip;
    if (isOutgoingFor(userId)) return toTrip;
    return null;
  }

  @override
  List<Object?> get props => [
        id,
        fromTripId,
        toTripId,
        fromUserId,
        toUserId,
        status,
        score,
        expiresAt,
        sessionId,
        fromTrip,
        toTrip,
      ];
}
