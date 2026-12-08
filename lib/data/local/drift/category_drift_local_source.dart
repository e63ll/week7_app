import 'package:drift/drift.dart';

import '../../../core/sync/sync_status.dart';
import '../../../domain/entities/category_entity.dart';
import '../category_local_source.dart';
import 'app_database.dart';

/// Drift (SQLite) implementation of [CategoryLocalSource].
class CategoryDriftLocalSource implements CategoryLocalSource {
  final AppDatabase _db;

  CategoryDriftLocalSource(this._db);

  CategoryEntity _toEntity(Category row) {
    return CategoryEntity(
      id: row.id,
      serverId: row.serverId,
      name: row.name,
      syncedName: row.syncedName ?? row.name,
      createAt: row.createAt,
      syncStatus: SyncStatus.values.byName(row.syncStatus),
    );
  }

  @override
  Future<List<CategoryEntity>> getAll() async {
    final rows = await _db.select(_db.categories).get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<CategoryEntity> insert(String name, SyncStatus status) async {
    final now = DateTime.now();
    final id = await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name,
            syncedName: Value(name),
            createAt: Value(now),
            syncStatus: Value(status.name),
          ),
        );
    return CategoryEntity(
      id: id,
      name: name,
      syncedName: name,
      createAt: now,
      syncStatus: status,
    );
  }

  @override
  Future<void> update(CategoryEntity category) async {
    await (_db.update(_db.categories)
          ..where((t) => t.id.equals(category.id)))
        .write(
      CategoriesCompanion(
        serverId: Value(category.serverId),
        name: Value(category.name),
        syncedName: Value(category.syncedName),
        createAt: Value(category.createAt),
        syncStatus: Value(category.syncStatus.name),
      ),
    );
  }

  @override
  Future<void> delete(int localId) async {
    await (_db.delete(_db.categories)
          ..where((t) => t.id.equals(localId)))
        .go();
  }

  @override
  Future<CategoryEntity?> getByServerId(int serverId) async {
    final row = await (_db.select(_db.categories)
          ..where((t) => t.serverId.equals(serverId)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<CategoryEntity>> getPending() async {
    final rows = await (_db.select(_db.categories)
          ..where((t) => t.syncStatus.equals(SyncStatus.synced.name).not()))
        .get();
    return rows.map(_toEntity).toList();
  }
}
