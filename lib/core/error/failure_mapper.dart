import '../network/api_error_mapper.dart';
import 'failures.dart';

/// User-facing copy for any [Failure]. Single place for bloc/UI error strings.
String mapFailureToMessage(Failure failure) {
  if (failure.message.trim().isNotEmpty) {
    return failure.message;
  }

  return switch (failure) {
    NetworkFailure() =>
      'Cannot reach the server. Check your connection and try again.',
    AuthFailure() => 'Session expired. Please sign in again.',
    NotFoundFailure() => 'The requested item was not found.',
    ConflictFailure() => 'This action could not be completed.',
    RateLimitFailure() => 'Too many requests. Please wait and try again.',
    ServerFailure() => 'Server error. Please try again.',
    UnknownFailure() => 'Something went wrong. Please try again.',
  };
}

Failure mapExceptionToFailure(Object error) {
  if (error is ApiException) {
    return _fromApiException(error);
  }
  if (error is Failure) {
    return error;
  }
  return UnknownFailure(error.toString());
}

Failure _fromApiException(ApiException error) {
  final status = error.statusCode;
  final message = error.message;

  if (status == 401) return AuthFailure(message);
  if (status == 403) return AuthFailure(message);
  if (status == 404) return NotFoundFailure(message);
  if (status == 409) return ConflictFailure(message);
  if (status == 429) return RateLimitFailure(message);

  if (error.code == 'RATE_LIMITED') {
    return RateLimitFailure(message);
  }

  if (message.toLowerCase().contains('cannot reach')) {
    return NetworkFailure(message);
  }

  return ServerFailure(message);
}
