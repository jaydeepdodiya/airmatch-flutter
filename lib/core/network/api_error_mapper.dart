import 'package:dio/dio.dart';

/// Maps Dio failures to user-facing messages. Repositories throw [ApiException].
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

String mapDioError(DioException error) {
  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.sendTimeout ||
      error.type == DioExceptionType.receiveTimeout) {
    return 'Cannot reach the server. Check your connection and try again.';
  }

  final data = error.response?.data;
  if (data is Map && data['error'] != null) {
    return data['error'].toString();
  }

  final status = error.response?.statusCode;
  if (status == 401) return 'Session expired. Please sign in again.';
  if (status == 403) return 'You do not have permission to do that.';
  if (status == 404) return 'The requested item was not found.';
  if (status == 409) return 'This action conflicts with the current state.';
  if (status == 429) return 'Too many requests. Please wait and try again.';

  return error.message ?? 'Something went wrong. Please try again.';
}

Never throwApiException(DioException error) {
  final data = error.response?.data;
  final code = data is Map ? data['code']?.toString() : null;
  throw ApiException(
    mapDioError(error),
    statusCode: error.response?.statusCode,
    code: code,
  );
}
