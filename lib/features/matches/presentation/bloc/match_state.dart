part of 'match_bloc.dart';

enum MatchStatus { initial, loading, success, failure }

class MatchState extends Equatable {
  const MatchState({
    this.status = MatchStatus.initial,
    this.pendingRequests = const [],
    this.acceptedRequests = const [],
    this.isSending = false,
    this.isResponding = false,
    this.errorMessage,
  });

  final MatchStatus status;
  final List<MatchRequest> pendingRequests;
  final List<MatchRequest> acceptedRequests;
  final bool isSending;
  final bool isResponding;
  final String? errorMessage;

  MatchState copyWith({
    MatchStatus? status,
    List<MatchRequest>? pendingRequests,
    List<MatchRequest>? acceptedRequests,
    bool? isSending,
    bool? isResponding,
    String? errorMessage,
  }) {
    return MatchState(
      status: status ?? this.status,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      acceptedRequests: acceptedRequests ?? this.acceptedRequests,
      isSending: isSending ?? this.isSending,
      isResponding: isResponding ?? this.isResponding,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        pendingRequests,
        acceptedRequests,
        isSending,
        isResponding,
        errorMessage,
      ];
}
