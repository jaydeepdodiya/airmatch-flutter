import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    on<TripCreateSubmitted>(_onCreateSubmitted);
    on<TripMatchesRequested>(_onMatchesRequested);
  }

  final GetTrips _getTrips;
  final CreateTrip _createTrip;
  final GetMatches _getMatches;

  Future<void> _onListRequested(
    TripListRequested event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(status: TripStatus.loading, errorMessage: null));
    try {
      final trips = await _getTrips();
      emit(state.copyWith(status: TripStatus.success, trips: trips));
    } catch (error) {
      emit(
        state.copyWith(status: TripStatus.failure, errorMessage: '$error'),
      );
    }
  }

  Future<void> _onCreateSubmitted(
    TripCreateSubmitted event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      await _createTrip(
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
      emit(state.copyWith(isSubmitting: false));
      add(const TripListRequested());
    } catch (error) {
      emit(
        state.copyWith(isSubmitting: false, errorMessage: '$error'),
      );
    }
  }

  Future<void> _onMatchesRequested(
    TripMatchesRequested event,
    Emitter<TripState> emit,
  ) async {
    emit(state.copyWith(matchesLoading: true, errorMessage: null));
    try {
      final matches = await _getMatches(event.tripId);
      emit(state.copyWith(matchesLoading: false, matches: matches));
    } catch (error) {
      emit(
        state.copyWith(
          matchesLoading: false,
          errorMessage: '$error',
        ),
      );
    }
  }
}
