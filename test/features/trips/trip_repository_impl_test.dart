import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/core/error/failures.dart';
import 'package:airmatch/core/error/result.dart';
import 'package:airmatch/core/network/api_error_mapper.dart';
import 'package:airmatch/features/trips/data/datasources/trip_remote_datasource.dart';
import 'package:airmatch/features/trips/data/models/trip_model.dart';
import 'package:airmatch/features/trips/data/repositories/trip_repository_impl.dart';

class _MockTripRemoteDataSource extends Mock implements TripRemoteDataSource {}

void main() {
  late _MockTripRemoteDataSource remote;
  late TripRepositoryImpl repository;

  final sampleTrip = TripModel(
    id: 'trip-1',
    airportIata: 'SFO',
    arrivalAt: DateTime.utc(2026, 6, 25, 14),
    destinationLabel: 'Downtown SF',
    destinationLat: 37.77,
    destinationLng: -122.42,
    partySize: 2,
    luggage: 'carry_on',
    vehiclePref: 'economy',
    status: 'SEARCHING',
  );

  setUpAll(() {
    registerFallbackValue(
      TripModel(
        id: 'fallback',
        airportIata: 'SFO',
        arrivalAt: DateTime.utc(2026, 1, 1),
        destinationLabel: 'Fallback',
        destinationLat: 0,
        destinationLng: 0,
        partySize: 1,
        luggage: 'carry_on',
        vehiclePref: 'economy',
        status: 'SEARCHING',
      ),
    );
  });

  setUp(() {
    remote = _MockTripRemoteDataSource();
    repository = TripRepositoryImpl(remote);
  });

  group('TripRepositoryImpl', () {
    test('getTrips returns Success with mapped page', () async {
      when(() => remote.fetchTrips(page: 1, limit: 20)).thenAnswer(
        (_) async => TripPageModel(
          trips: [sampleTrip],
          page: 1,
          total: 1,
          hasMore: false,
        ),
      );

      final result = await repository.getTrips();

      expect(result, isA<Success>());
      final page = (result as Success).value;
      expect(page.trips, [sampleTrip]);
      expect(page.hasMore, isFalse);
    });

    test('getTrips returns Failed on ApiException', () async {
      when(() => remote.fetchTrips(page: 1, limit: 20)).thenThrow(
        const ApiException('Cannot reach the server', statusCode: null),
      );

      final result = await repository.getTrips();

      expect(result, isA<Failed>());
      expect((result as Failed).failure, isA<NetworkFailure>());
    });

    test('createTrip returns Failed on conflict', () async {
      when(() => remote.createTrip(any())).thenThrow(
        const ApiException('Duplicate trip', statusCode: 409),
      );

      final result = await repository.createTrip(
        airportIata: 'SFO',
        arrivalAt: DateTime.utc(2026, 6, 25),
        destinationLabel: 'SF',
        destinationLat: 1,
        destinationLng: 2,
        partySize: 1,
        luggage: 'carry_on',
        vehiclePref: 'economy',
      );

      expect(result, isA<Failed>());
      expect((result as Failed).failure, isA<ConflictFailure>());
    });
  });
}
