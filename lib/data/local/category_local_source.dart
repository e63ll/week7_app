import '../../core/sync/sync_status.dart';
import '../../domain/entities/category_entity.dart';

/// Abstract local storage contract for categories.
/// Implemented by both the Drift (SQLite) and Hive (NoSQL) engines —
/// the rest of the app depends only on this interface.
abstract class CategoryLocalSource {
  /// All locally stored categories (including pending ones).
  Future<List<CategoryEntity>> getAll();

  /// Inserts a new local record and returns it (with its local id).
  Future<CategoryEntity> insert(String name, SyncStatus status);

  /// Updates an existing local record.
  Future<void> update(CategoryEntity category);

  /// Permanently removes a local record by its local id.
  Future<void> delete(int localId);

  /// Finds a local record by its server id (null if unknown).
  Future<CategoryEntity?> getByServerId(int serverId);

  /// All records waiting to be pushed (create / update / delete).
  Future<List<CategoryEntity>> getPending();
}
