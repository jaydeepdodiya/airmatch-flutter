import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:airmatch/core/error/result.dart';
import 'package:airmatch/features/matches/domain/entities/match_request.dart';
import 'package:airmatch/features/matches/domain/repositories/match_repository.dart';
import 'package:airmatch/features/matches/domain/usecases/get_match_requests.dart';
import 'package:airmatch/features/matches/domain/usecases/respond_to_match_request.dart';
import 'package:airmatch/features/matches/domain/usecases/send_match_request.dart';
import 'package:airmatch/features/matches/presentation/bloc/match_bloc.dart';

class _MockMatchRepository extends Mock implements MatchRepository {}

void main() {
  late _MockMatchRepository repository;
  late MatchBloc bloc;

  const pendingRequest = MatchRequest(
    id: 'req-1',
    fromTripId: 'trip-a',
    toTripId: 'trip-b',
    fromUserId: 'user-a',
    toUserId: 'user-b',
    status: MatchRequestStatus.pending,
    score: 0.8,
  );

  setUp(() {
    repository = _MockMatchRepository();
    bloc = MatchBloc(
      getMatchRequests: GetMatchRequests(repository),
      sendMatchRequest: SendMatchRequest(repository),
      respondToMatchRequest: RespondToMatchRequest(repository),
    );
  });

  tearDown(() => bloc.close());

  blocTest<MatchBloc, MatchState>(
    'loads pending and accepted requests',
    build: () {
      when(
        () => repository.getMatchRequests(status: MatchRequestStatus.pending),
      ).thenAnswer((_) async => Success([pendingRequest]));
      when(
        () => repository.getMatchRequests(status: MatchRequestStatus.accepted),
      ).thenAnswer((_) async => const Success([]));
      return bloc;
    },
    act: (bloc) => bloc.add(const MatchListRequested()),
    expect: () => [
      const MatchState(status: MatchStatus.loading),
      const MatchState(
        status: MatchStatus.success,
        pendingRequests: [pendingRequest],
      ),
    ],
  );
}
