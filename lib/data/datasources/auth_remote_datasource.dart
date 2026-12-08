import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_error_handler.dart';
import '../models/auth_response_model.dart';

/// Contract for remote authentication calls.
abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(String email, String password);

  Future<void> register(String email, String password);
}

/// Dio-based implementation of [AuthRemoteDataSource].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    try {
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );
      return AuthResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      await _dio.post(
        ApiConstants.registerEndpoint,
        data: {'email': email, 'password': password},
      );
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
