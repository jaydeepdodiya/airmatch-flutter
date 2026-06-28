import 'package:equatable/equatable.dart';

import '../../../trips/domain/entities/trip.dart';

class ChatSession extends Equatable {
  const ChatSession({
    required this.id,
    required this.matchRequestId,
    required this.fromTripId,
    required this.toTripId,
    required this.participantIds,
    this.status = 'active',
    this.fromTrip,
    this.toTrip,
  });

  final String id;
  final String matchRequestId;
  final String fromTripId;
  final String toTripId;
  final List<String> participantIds;
  final String status;
  final Trip? fromTrip;
  final Trip? toTrip;

  String counterpartyUserId(String currentUserId) {
    return participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => participantIds.first,
    );
  }

  @override
  List<Object?> get props => [
        id,
        matchRequestId,
        fromTripId,
        toTripId,
        participantIds,
        status,
        fromTrip,
        toTrip,
      ];
}
