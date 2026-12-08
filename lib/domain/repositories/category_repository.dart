import '../entities/category_entity.dart';

/// Contract for offline-first category operations (domain layer).
///
/// Reads always come from local storage. Writes are saved locally first
/// (with a pending [SyncStatus]) and pushed to the server best-effort.
abstract class CategoryRepository {
  /// Local-first read: returns locally stored categories.
  Future<List<CategoryEntity>> getCategories();

  /// Saves locally as pendingCreate, then tries to push.
  Future<CategoryEntity> createCategory(String name);

  /// Saves locally as pendingUpdate, then tries to push.
  Future<CategoryEntity> updateCategory(int id, String name);

  /// Permanent delete: marks pendingDelete (or removes if never synced),
  /// then tries to push the deletion.
  Future<void> deleteCategory(int id);

  /// Removes the local record only; the server copy is kept.
  Future<void> deleteLocalOnly(int id);

  /// Two-phase sync: push pending changes, then pull & merge.
  Future<void> sync();
}
