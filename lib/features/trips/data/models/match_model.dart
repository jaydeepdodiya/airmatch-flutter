import '../../domain/entities/match_result.dart';
import 'trip_model.dart';

class MatchModel extends MatchResult {
  const MatchModel({
    required super.trip,
    required super.score,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      trip: TripModel.fromJson(json['trip'] as Map<String, dynamic>),
      score: (json['score'] as num).toDouble(),
    );
  }
}
