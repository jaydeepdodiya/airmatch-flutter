import '../../../trips/data/models/trip_model.dart';
import '../../domain/entities/match_request.dart';

class MatchRequestModel extends MatchRequest {
  const MatchRequestModel({
    required super.id,
    required super.fromTripId,
    required super.toTripId,
    required super.fromUserId,
    required super.toUserId,
    required super.status,
    required super.score,
    super.expiresAt,
    super.sessionId,
    super.fromTrip,
    super.toTrip,
  });

  factory MatchRequestModel.fromJson(Map<String, dynamic> json) {
    return MatchRequestModel(
      id: json['id'] as String,
      fromTripId: json['fromTripId'] as String,
      toTripId: json['toTripId'] as String,
      fromUserId: json['fromUserId'] as String,
      toUserId: json['toUserId'] as String,
      status: _parseStatus(json['status'] as String),
      score: (json['score'] as num).toDouble(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      sessionId: json['sessionId'] as String?,
      fromTrip: json['fromTrip'] != null
          ? TripModel.fromJson(json['fromTrip'] as Map<String, dynamic>)
          : null,
      toTrip: json['toTrip'] != null
          ? TripModel.fromJson(json['toTrip'] as Map<String, dynamic>)
          : null,
    );
  }

  static MatchRequestStatus _parseStatus(String value) {
    return switch (value) {
      'accepted' => MatchRequestStatus.accepted,
      'declined' => MatchRequestStatus.declined,
      _ => MatchRequestStatus.pending,
    };
  }
}
