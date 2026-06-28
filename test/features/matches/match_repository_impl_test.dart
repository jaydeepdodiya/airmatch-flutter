import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/core/error/failures.dart';
import 'package:airmatch/core/error/result.dart';
import 'package:airmatch/core/network/api_error_mapper.dart';
import 'package:airmatch/features/matches/data/datasources/match_remote_datasource.dart';
import 'package:airmatch/features/matches/data/repositories/match_repository_impl.dart';
import 'package:airmatch/features/matches/data/models/match_request_model.dart';
import 'package:airmatch/features/matches/domain/entities/match_request.dart';

class _MockMatchRemoteDataSource extends Mock
    implements MatchRemoteDataSource {}

void main() {
  late _MockMatchRemoteDataSource remote;
  late MatchRepositoryImpl repository;

  const sampleRequest = MatchRequestModel(
    id: 'req-1',
    fromTripId: 'trip-a',
    toTripId: 'trip-b',
    fromUserId: 'user-a',
    toUserId: 'user-b',
    status: MatchRequestStatus.pending,
    score: 0.8,
  );

  setUp(() {
    remote = _MockMatchRemoteDataSource();
    repository = MatchRepositoryImpl(remote);
  });

  group('MatchRepositoryImpl', () {
    test('getMatchRequests returns Success', () async {
      when(
        () => remote.fetchMatchRequests(status: MatchRequestStatus.pending),
      ).thenAnswer((_) async => [sampleRequest]);

      final result = await repository.getMatchRequests(
        status: MatchRequestStatus.pending,
      );

      expect(result, isA<Success>());
      expect((result as Success).value, [sampleRequest]);
    });

    test('sendMatchRequest returns Failed on not found', () async {
      when(
        () => remote.sendMatchRequest(
          fromTripId: any(named: 'fromTripId'),
          toTripId: any(named: 'toTripId'),
          score: any(named: 'score'),
        ),
      ).thenThrow(
        const ApiException('Target trip not found', statusCode: 404),
      );

      final result = await repository.sendMatchRequest(
        fromTripId: 'trip-a',
        toTripId: 'trip-b',
        score: 0.8,
      );

      expect(result, isA<Failed>());
      expect((result as Failed).failure, isA<NotFoundFailure>());
    });
  });
}
