/// Custom exception carrying a user-friendly message (and optional status code).
/// Thrown by data sources after [ApiErrorHandler] parses a DioException.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
