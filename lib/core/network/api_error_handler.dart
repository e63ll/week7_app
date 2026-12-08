import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Converts [DioException]s into user-friendly [ApiException]s.
///
/// Handles connectivity/timeout errors and parses ASP.NET Core
/// `ProblemDetails` responses (`title`, `errors` dictionary, `message`).
class ApiErrorHandler {
  static ApiException handle(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException('Connection timeout. Please try again.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Bad certificate.');
      case DioExceptionType.badResponse:
        return _handleBadResponse(error.response);
      case DioExceptionType.unknown:
        return const ApiException('Unexpected error occurred.');
    }
  }

  static ApiException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      // ProblemDetails: { "errors": { "Email": ["..."], "Password": ["..."] } }
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final messages = <String>[];
        errors.forEach((key, value) {
          if (value is List) {
            messages.addAll(value.map((e) => e.toString()));
          }
        });
        if (messages.isNotEmpty) {
          return ApiException(messages.join('\n'), statusCode: statusCode);
        }
      }

      // Simple shapes: { "message": "..." } / { "title": "..." } / { "detail": "..." }
      final message = data['message'] ?? data['title'] ?? data['detail'];
      if (message is String && message.isNotEmpty) {
        return ApiException(message, statusCode: statusCode);
      }
    }

    if (data is String && data.isNotEmpty) {
      return ApiException(data, statusCode: statusCode);
    }

    return ApiException(
      statusCode == 401
          ? 'Unauthorized. Please login again.'
          : 'Something went wrong. Please try again.',
      statusCode: statusCode,
    );
  }
}
