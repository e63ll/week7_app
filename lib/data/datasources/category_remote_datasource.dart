import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../../core/network/api_error_handler.dart';
import '../models/category_model.dart';

/// Contract for remote category CRUD calls.
abstract class CategoryRemoteDataSource {
  Future<List<CategoryModel>> fetchCategories();

  Future<CategoryModel> createCategory(String name);

  Future<CategoryModel> updateCategory(int id, String name);

  Future<void> deleteCategory(int id);
}

/// Dio-based implementation of [CategoryRemoteDataSource].
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final Dio _dio;

  CategoryRemoteDataSourceImpl(this._dio);

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categoriesEndpoint);
      final list = response.data as List<dynamic>;
      return list
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<CategoryModel> createCategory(String name) async {
    try {
      final response = await _dio.post(
        ApiConstants.categoriesEndpoint,
        data: {'name': name},
      );
      return CategoryModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<CategoryModel> updateCategory(int id, String name) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.categoriesEndpoint}/$id',
        data: {'id': id, 'name': name},
      );
      return CategoryModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await _dio.delete('${ApiConstants.categoriesEndpoint}/$id');
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
