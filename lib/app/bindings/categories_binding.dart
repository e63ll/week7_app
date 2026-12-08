import 'package:get/get.dart';

import '../../core/services/network_service.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/delete_local_category_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/sync_categories_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../../features/categories/controllers/category_controller.dart';

/// Route-scoped binding for the categories screen.
class CategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CategoryController(
        Get.find<GetCategoriesUseCase>(),
        Get.find<CreateCategoryUseCase>(),
        Get.find<UpdateCategoryUseCase>(),
        Get.find<DeleteCategoryUseCase>(),
        Get.find<SyncCategoriesUseCase>(),
        Get.find<DeleteLocalCategoryUseCase>(),
        Get.find<NetworkService>(),
      ),
    );
  }
}
