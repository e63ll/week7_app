import '../../core/network/api_exception.dart';
import '../../core/sync/sync_status.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';
import '../local/category_local_source.dart';

/// Offline-first implementation of [CategoryRepository].
///
/// - Reads come from local storage (instant, works offline).
/// - Writes are saved locally first with a pending [SyncStatus], then
///   pushed to the server best-effort.
/// - 4xx responses trigger a rollback; network errors keep the record
///   pending for the next [sync].
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remote;
  final CategoryLocalSource local;

  CategoryRepositoryImpl(this.remote, this.local);

  @override
  Future<List<CategoryEntity>> getCategories() => local.getAll();

  @override
  Future<CategoryEntity> createCategory(String name) async {
    final created = await local.insert(name, SyncStatus.pendingCreate);
    await _pushCreate(created);
    final all = await local.getAll();
    return all.firstWhere((e) => e.id == created.id, orElse: () => created);
  }

  @override
  Future<CategoryEntity> updateCategory(int id, String name) async {
    final current = await _findLocal(id);
    // Never synced yet → it is still just a pending create.
    final status =
        current.serverId == null ? SyncStatus.pendingCreate : SyncStatus.pendingUpdate;
    await local.update(current.copyWith(name: name, syncStatus: status));
    await _pushUpdate(id);
    return _reload(id);
  }

  @override
  Future<void> deleteCategory(int id) async {
    final current = await _findLocal(id);
    if (current.serverId == null) {
      // Never reached the server → remove locally, nothing to push.
      await local.delete(id);
      return;
    }
    await local.update(current.copyWith(syncStatus: SyncStatus.pendingDelete));
    await _pushDelete(id);
  }

  @override
  Future<void> deleteLocalOnly(int id) => local.delete(id);

  /// Two-phase sync: push pending changes, then pull & merge.
  @override
  Future<void> sync() async {
    await _pushPending();
    await _pullAndMerge();
  }

  // ---------------------------------------------------------------------------
  // Push phase
  // ---------------------------------------------------------------------------

  Future<void> _pushPending() async {
    final pending = await local.getPending();
    for (final item in pending) {
      switch (item.syncStatus) {
        case SyncStatus.pendingCreate:
          await _pushCreate(item);
          break;
        case SyncStatus.pendingUpdate:
          await _pushUpdate(item.id);
          break;
        case SyncStatus.pendingDelete:
          await _pushDelete(item.id);
          break;
        case SyncStatus.synced:
          break;
      }
    }
  }

  Future<void> _pushCreate(CategoryEntity item) async {
    try {
      final created = await remote.createCategory(item.name);
      await local.update(
        item.copyWith(
          serverId: created.serverId ?? created.id,
          syncedName: item.name,
          syncStatus: SyncStatus.synced,
        ),
      );
    } on ApiException catch (e) {
      if (_isClientError(e)) {
        // Server rejected the record → rollback (remove it locally).
        await local.delete(item.id);
      }
      // Network error → stays pending for the next sync.
    }
  }

  Future<void> _pushUpdate(int localId) async {
    final item = await _findLocal(localId);
    if (item.serverId == null) return;
    try {
      await remote.updateCategory(item.serverId!, item.name);
      await local.update(
        item.copyWith(syncedName: item.name, syncStatus: SyncStatus.synced),
      );
    } on ApiException catch (e) {
      if (_isClientError(e)) {
        // Rollback: restore the last synced name.
        await local.update(
          item.copyWith(name: item.syncedName, syncStatus: SyncStatus.synced),
        );
      }
    }
  }

  Future<void> _pushDelete(int localId) async {
    final item = await _findLocal(localId);
    if (item.serverId == null) {
      await local.delete(localId);
      return;
    }
    try {
      await remote.deleteCategory(item.serverId!);
      await local.delete(localId);
    } on ApiException catch (e) {
      if (_isClientError(e)) {
        // Rollback: restore the record as synced.
        await local.update(item.copyWith(syncStatus: SyncStatus.synced));
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Pull phase
  // ---------------------------------------------------------------------------

  Future<void> _pullAndMerge() async {
    final List<CategoryEntity> serverItems;
    try {
      serverItems = await remote.fetchCategories();
    } on ApiException {
      return; // Offline / server error → keep local state untouched.
    }

    final serverIds = <int>{};
    for (final serverItem in serverItems) {
      final sid = serverItem.serverId ?? serverItem.id;
      serverIds.add(sid);
      final existing = await local.getByServerId(sid);
      if (existing == null) {
        // New on the server → insert locally as synced.
        final inserted = await local.insert(serverItem.name, SyncStatus.synced);
        await local.update(
          inserted.copyWith(
            serverId: sid,
            syncedName: serverItem.name,
            createAt: serverItem.createAt,
          ),
        );
      } else if (existing.syncStatus == SyncStatus.synced) {
        // No local changes → refresh from the server copy.
        await local.update(
          existing.copyWith(
            name: serverItem.name,
            syncedName: serverItem.name,
            createAt: serverItem.createAt,
          ),
        );
      }
      // Pending local changes win — never overwrite them with server data.
    }

    // Synced local items missing from the server were deleted elsewhere.
    final localItems = await local.getAll();
    for (final localItem in localItems) {
      if (localItem.syncStatus == SyncStatus.synced &&
          localItem.serverId != null &&
          !serverIds.contains(localItem.serverId)) {
        await local.delete(localItem.id);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<CategoryEntity> _findLocal(int localId) async {
    final all = await local.getAll();
    return all.firstWhere((c) => c.id == localId);
  }

  Future<CategoryEntity> _reload(int localId) async {
    final all = await local.getAll();
    return all.firstWhere((c) => c.id == localId);
  }

  /// True for 4xx responses (server understood & rejected the request).
  bool _isClientError(ApiException e) =>
      e.statusCode != null && e.statusCode! >= 400 && e.statusCode! < 500;
}
