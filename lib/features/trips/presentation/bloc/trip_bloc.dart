import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../../trips/domain/entities/match_result.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/create_trip.dart';
import '../../../trips/domain/usecases/get_matches.dart';
import '../../../trips/domain/usecases/get_trips.dart';

part 'trip_event.dart';
part 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  TripBloc({
    required GetTrips getTrips,
    required CreateTrip createTrip,
    required GetMatches getMatches,
  })  : _getTrips = getTrips,
        _createTrip = createTrip,
        _getMatches = getMatches,
        super(const TripState()) {
    on<TripListRequested>(_onListRequested);
    on<TripLoadMoreRequested>(_onLoadMoreRequested);
    on<TripCreateSubmitted>(_onCreateSubmitted);
    on<TripMatchesRequested>(_onMatchesRequested);
  }

  static const _pageSize = 20;

  final GetTrips _getTrips;
  final CreateTrip _createTrip;
  final GetMatches _getMatches;

  Future<void> _onListRequested(
    TripListRequested event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(status: TripStatus.loading, errorMessage: null));
    final result = await _getTrips(page: 1, limit: _pageSize);
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: TripStatus.success,
            trips: value.trips,
            currentPage: value.page,
            hasMore: value.hasMore,
            totalTrips: value.total,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: TripStatus.failure,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onLoadMoreRequested(
    TripLoadMoreRequested event,
    Emitter<TripState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true, errorMessage: null));
    final result = await _getTrips(
      page: state.currentPage + 1,
      limit: _pageSize,
    );
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            isLoadingMore: false,
            trips: [...state.trips, ...value.trips],
            currentPage: value.page,
            hasMore: value.hasMore,
            totalTrips: value.total,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            isLoadingMore: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onCreateSubmitted(
    TripCreateSubmitted event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    final result = await _createTrip(
      airportIata: event.airportIata,
      terminal: event.terminal,
      arrivalAt: event.arrivalAt,
      destinationLabel: event.destinationLabel,
      destinationLat: event.destinationLat,
      destinationLng: event.destinationLng,
      partySize: event.partySize,
      luggage: event.luggage,
      vehiclePref: event.vehiclePref,
    );
    switch (result) {
      case Success():
        emit(state.copyWith(isSubmitting: false));
        add(const TripListRequested());
      case Failed(:final failure):
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }

  Future<void> _onMatchesRequested(
    TripMatchesRequested event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(matchesLoading: true, errorMessage: null));
    final result = await _getMatches(event.tripId);
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(matchesLoading: false, matches: value));
      case Failed(:final failure):
        emit(
          state.copyWith(
            matchesLoading: false,
            errorMessage: mapFailureToMessage(failure),
          ),
        );
    }
  }
}
