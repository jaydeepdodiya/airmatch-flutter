import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/match_request.dart';
import '../../domain/usecases/get_match_requests.dart';
import '../../domain/usecases/respond_to_match_request.dart';
import '../../domain/usecases/send_match_request.dart';

part 'match_event.dart';
part 'match_state.dart';

class MatchBloc extends Bloc<MatchEvent, MatchState> {
  MatchBloc({
    required GetMatchRequests getMatchRequests,
    required SendMatchRequest sendMatchRequest,
    required RespondToMatchRequest respondToMatchRequest,
  })  : _getMatchRequests = getMatchRequests,
        _sendMatchRequest = sendMatchRequest,
        _respondToMatchRequest = respondToMatchRequest,
        super(const MatchState()) {
    on<MatchListRequested>(_onListRequested);
    on<MatchRequestSent>(_onRequestSent);
    on<MatchRespondSubmitted>(_onRespondSubmitted);
  }

  final GetMatchRequests _getMatchRequests;
  final SendMatchRequest _sendMatchRequest;
  final RespondToMatchRequest _respondToMatchRequest;

  Future<void> _onListRequested(
    MatchListRequested event,
    Emitter<MatchState> emit,
  ) async {
    emit(state.copyWith(status: MatchStatus.loading, errorMessage: null));

    final pendingResult =
        await _getMatchRequests(status: MatchRequestStatus.pending);
    final acceptedResult =
        await _getMatchRequests(status: MatchRequestStatus.accepted);

    final failure = pendingResult.failureOrNull ?? acceptedResult.failureOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: MatchStatus.failure,
          errorMessage: mapFailureToMessage(failure),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MatchStatus.success,
        pendingRequests: pendingResult.valueOrNull ?? const [],
        acceptedRequests: acceptedResult.valueOrNull ?? const [],
      ),
    );
  }

  Future<void> _onRequestSent(
    MatchRequestSent event,
    Emitter<MatchState> emit,
  ) async {
    emit(state.copyWith(isSending: true, errorMessage: null));
    final result = await _sendMatchRequest(
      fromTripId: event.fromTripId,
      toTripId: event.toTripId,
      score: event.score,
    );
    switch (result) {
      case Success():
        emit(state.copyWith(isSending: false));
        add(const MatchListRequested());
      case Failed(:final failure):
        emit(
          state.copyWith(
            isSending: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onRespondSubmitted(
    MatchRespondSubmitted event,
    Emitter<MatchState> emit,
  ) async {
    emit(state.copyWith(isResponding: true, errorMessage: null));
    final result = await _respondToMatchRequest(
      id: event.requestId,
      accept: event.accept,
    );
    switch (result) {
      case Success():
        emit(state.copyWith(isResponding: false));
        add(const MatchListRequested());
      case Failed(:final failure):
        emit(
          state.copyWith(
            isResponding: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  bool hasPendingRequest({
    required String fromTripId,
    required String toTripId,
  }) {
    return state.pendingRequests.any(
      (request) =>
          request.fromTripId == fromTripId && request.toTripId == toTripId,
    );
  }
}
