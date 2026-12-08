import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week7_app/core/network/api_error_handler.dart';
import 'package:week7_app/core/network/api_exception.dart';

DioException badResponse(Map<String, dynamic> data, int statusCode) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
  );
}

void main() {
  group('ApiErrorHandler', () {
    test('parses ProblemDetails errors dictionary', () {
      final error = badResponse({
        'title': 'One or more validation errors occurred.',
        'errors': {
          'Email': ['The Email field is required.'],
          'Password': ['The Password field is required.'],
        },
      }, 400);

      final result = ApiErrorHandler.handle(error);

      expect(result, isA<ApiException>());
      expect(result.message, contains('The Email field is required.'));
      expect(result.message, contains('The Password field is required.'));
      expect(result.statusCode, 400);
    });

    test('parses simple message field', () {
      final error = badResponse({'message': 'Invalid email or password.'}, 401);

      final result = ApiErrorHandler.handle(error);

      expect(result.message, 'Invalid email or password.');
      expect(result.statusCode, 401);
    });

    test('maps connection errors to a friendly message', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final result = ApiErrorHandler.handle(error);

      expect(result.message, 'No internet connection.');
    });

    test('maps timeouts to a friendly message', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final result = ApiErrorHandler.handle(error);

      expect(result.message, contains('timeout'));
    });
  });
}
