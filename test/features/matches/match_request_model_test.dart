import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/features/matches/data/models/match_request_model.dart';
import 'package:airmatch/features/matches/domain/entities/match_request.dart';

void main() {
  test('MatchRequestModel parses backend JSON', () {
    final model = MatchRequestModel.fromJson({
      'id': 'req-1',
      'fromTripId': 'trip-a',
      'toTripId': 'trip-b',
      'fromUserId': 'user-a',
      'toUserId': 'user-b',
      'status': 'pending',
      'score': 0.82,
      'expiresAt': '2026-06-20T12:00:00.000Z',
      'fromTrip': {
        'id': 'trip-a',
        'airportIata': 'SFO',
        'arrivalAt': '2026-06-20T10:00:00.000Z',
        'destinationLabel': 'Downtown',
        'destinationLat': 37.77,
        'destinationLng': -122.41,
        'partySize': 1,
        'luggage': 'carry_on',
        'vehiclePref': 'economy',
        'status': 'SEARCHING',
      },
    });

    expect(model.id, 'req-1');
    expect(model.status, MatchRequestStatus.pending);
    expect(model.score, 0.82);
    expect(model.fromTrip?.airportIata, 'SFO');
    expect(model.isIncomingFor('user-b'), isTrue);
  });
}
