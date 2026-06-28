import 'package:flutter_test/flutter_test.dart';

import 'package:airmatch/core/error/failure_mapper.dart';
import 'package:airmatch/core/error/failures.dart';
import 'package:airmatch/core/network/api_error_mapper.dart';

void main() {
  group('mapFailureToMessage', () {
    test('uses failure message when present', () {
      final message = mapFailureToMessage(
        const ServerFailure('Trip could not be saved'),
      );
      expect(message, 'Trip could not be saved');
    });

    test('falls back to default for empty network failure', () {
      final message = mapFailureToMessage(const NetworkFailure());
      expect(message, contains('Cannot reach the server'));
    });
  });

  group('mapExceptionToFailure', () {
    test('maps 401 to AuthFailure', () {
      final failure = mapExceptionToFailure(
        const ApiException('Session expired', statusCode: 401),
      );
      expect(failure, isA<AuthFailure>());
    });

    test('maps 404 to NotFoundFailure', () {
      final failure = mapExceptionToFailure(
        const ApiException('Not found', statusCode: 404),
      );
      expect(failure, isA<NotFoundFailure>());
    });
  });
}
