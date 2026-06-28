part of 'match_bloc.dart';

sealed class MatchEvent extends Equatable {
  const MatchEvent();

  @override
  List<Object?> get props => [];
}

class MatchListRequested extends MatchEvent {
  const MatchListRequested();
}

class MatchRequestSent extends MatchEvent {
  const MatchRequestSent({
    required this.fromTripId,
    required this.toTripId,
    required this.score,
  });

  final String fromTripId;
  final String toTripId;
  final double score;

  @override
  List<Object?> get props => [fromTripId, toTripId, score];
}

class MatchRespondSubmitted extends MatchEvent {
  const MatchRespondSubmitted({
    required this.requestId,
    required this.accept,
  });

  final String requestId;
  final bool accept;

  @override
  List<Object?> get props => [requestId, accept];
}
