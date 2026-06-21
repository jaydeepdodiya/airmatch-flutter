import 'package:equatable/equatable.dart';

import 'trip.dart';

class MatchResult extends Equatable {
  const MatchResult({
    required this.trip,
    required this.score,
  });

  final Trip trip;
  final double score;

  @override
  List<Object?> get props => [trip, score];
}
