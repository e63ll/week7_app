import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../services/token_storage_service.dart';

/// Dio interceptor that:
/// - injects the stored access token as a `Bearer` header on every request
/// - on 401 (expired/invalid token): clears stored tokens and redirects to login
class AuthInterceptor extends Interceptor {
  final TokenStorageService _storage;

  AuthInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _storage.clearTokens();
      Get.offAllNamed(AppRoutes.login);
    }
    handler.next(err);
  }
}
