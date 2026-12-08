import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/token_storage_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/local/category_local_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/delete_local_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/sync_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../../features/auth/controllers/auth_controller.dart';

/// Global binding — registers app-scoped dependencies once at startup:
/// storage, Dio, data sources, repositories, use cases and the auth controller.
/// The [localSource] (Drift or Hive) is chosen in `main.dart`.
class InitialBinding extends Bindings {
  final CategoryLocalSource localSource;

  InitialBinding(this.localSource);

  @override
  void dependencies() {
    // Core
    Get.put<TokenStorageService>(TokenStorageService(), permanent: true);
    Get.put<DioClient>(
      DioClient(Get.find<TokenStorageService>()),
      permanent: true,
    );

    // Data sources
    Get.put<AuthRemoteDataSource>(
      AuthRemoteDataSourceImpl(Get.find<DioClient>().dio),
    );
    Get.put<CategoryRemoteDataSource>(
      CategoryRemoteDataSourceImpl(Get.find<DioClient>().dio),
    );

    // Repositories
    Get.put<AuthRepository>(
      AuthRepositoryImpl(Get.find<AuthRemoteDataSource>()),
    );
    Get.put<CategoryLocalSource>(localSource, permanent: true);
    Get.put<CategoryRepository>(
      CategoryRepositoryImpl(
        Get.find<CategoryRemoteDataSource>(),
        localSource,
      ),
    );

    // Use cases
    Get.put(LoginUseCase(Get.find<AuthRepository>()));
    Get.put(RegisterUseCase(Get.find<AuthRepository>()));
    Get.put(GetCategoriesUseCase(Get.find<CategoryRepository>()));
    Get.put(CreateCategoryUseCase(Get.find<CategoryRepository>()));
    Get.put(UpdateCategoryUseCase(Get.find<CategoryRepository>()));
    Get.put(DeleteCategoryUseCase(Get.find<CategoryRepository>()));
    Get.put(SyncCategoriesUseCase(Get.find<CategoryRepository>()));
    Get.put(DeleteLocalCategoryUseCase(Get.find<CategoryRepository>()));

    // App-scoped controller
    Get.put(
      AuthController(
        Get.find<LoginUseCase>(),
        Get.find<RegisterUseCase>(),
        Get.find<TokenStorageService>(),
      ),
      permanent: true,
    );
  }
}
