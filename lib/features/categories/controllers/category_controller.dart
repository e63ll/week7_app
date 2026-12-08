import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/services/network_service.dart';
import '../../../core/sync/sync_status.dart';
import '../../../domain/entities/category_entity.dart';
import '../../../domain/usecases/create_category_usecase.dart';
import '../../../domain/usecases/delete_category_usecase.dart';
import '../../../domain/usecases/delete_local_category_usecase.dart';
import '../../../domain/usecases/get_categories_usecase.dart';
import '../../../domain/usecases/sync_categories_usecase.dart';
import '../../../domain/usecases/update_category_usecase.dart';

/// Categories controller — offline-first CRUD with sync state,
/// statistics and automatic sync when connectivity returns.
class CategoryController extends GetxController {
  final GetCategoriesUseCase getCategoriesUseCase;
  final CreateCategoryUseCase createCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;
  final SyncCategoriesUseCase syncCategoriesUseCase;
  final DeleteLocalCategoryUseCase deleteLocalCategoryUseCase;
  final NetworkService networkService;

  CategoryController(
    this.getCategoriesUseCase,
    this.createCategoryUseCase,
    this.updateCategoryUseCase,
    this.deleteCategoryUseCase,
    this.syncCategoriesUseCase,
    this.deleteLocalCategoryUseCase,
    this.networkService,
  );

  final RxList<CategoryEntity> categories = <CategoryEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSyncing = false.obs;
  final RxnString errorMessage = RxnString();

  Worker? _syncWorker;

  /// Number of records matching the server.
  int get syncedCount =>
      categories.where((c) => c.syncStatus == SyncStatus.synced).length;

  /// Number of records waiting to be pushed.
  int get pendingCount => categories.where((c) => c.isPending).length;

  @override
  void onInit() {
    super.onInit();
    _init();
    // Auto-sync whenever connectivity returns.
    _syncWorker = ever(networkService.isOnline, (bool online) {
      if (online) sync();
    });
  }

  Future<void> _init() async {
    await loadCategories();
    if (networkService.isOnline.value) await sync();
  }

  @override
  void onClose() {
    _syncWorker?.dispose();
    super.onClose();
  }

  /// Loads categories from local storage (instant, works offline).
  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      categories.assignAll(await getCategoriesUseCase());
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } finally {
      isLoading.value = false;
    }
  }

  /// Pull-to-refresh: reload local data, then sync if online.
  Future<void> refreshCategories() async {
    await loadCategories();
    if (networkService.isOnline.value) await sync();
  }

  /// Runs the two-phase sync (push pending → pull & merge).
  Future<void> sync() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      await syncCategoriesUseCase();
      categories.assignAll(await getCategoriesUseCase());
    } on ApiException catch (e) {
      Get.snackbar('Sync failed', e.message, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSyncing.value = false;
    }
  }

  /// Creates a category locally (pending) and pushes it best-effort.
  Future<bool> addCategory(String name) async {
    try {
      await createCategoryUseCase(name.trim());
      categories.assignAll(await getCategoriesUseCase());
      return true;
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  /// Renames a category locally (pending) and pushes it best-effort.
  Future<bool> editCategory(int id, String name) async {
    try {
      await updateCategoryUseCase(id, name.trim());
      categories.assignAll(await getCategoriesUseCase());
      return true;
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  /// Permanent delete: removes locally AND deletes on the server.
  Future<bool> removeCategory(int id) async {
    try {
      await deleteCategoryUseCase(id);
      categories.assignAll(await getCategoriesUseCase());
      return true;
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  /// Local-only delete: removes from the phone, keeps the server copy.
  Future<bool> removeLocalOnly(int id) async {
    try {
      await deleteLocalCategoryUseCase(id);
      categories.assignAll(await getCategoriesUseCase());
      return true;
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }
}
