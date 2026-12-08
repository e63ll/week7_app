import 'package:hive/hive.dart';

import '../../../core/sync/sync_status.dart';
import '../../../domain/entities/category_entity.dart';
import '../category_local_source.dart';

/// Hive (NoSQL) implementation of [CategoryLocalSource].
/// Records are stored as plain maps (no code generation needed).
class CategoryHiveLocalSource implements CategoryLocalSource {
  static const String boxName = 'categories';

  late final Box<dynamic> _box;

  /// Opens the Hive box. Must be awaited before first use.
  Future<void> init() async {
    _box = await Hive.openBox(boxName);
  }

  CategoryEntity _toEntity(Map<dynamic, dynamic> map) {
    final name = map['name'] as String;
    return CategoryEntity(
      id: map['id'] as int,
      serverId: map['serverId'] as int?,
      name: name,
      syncedName: map['syncedName'] as String? ?? name,
      createAt: map['createAt'] != null
          ? DateTime.tryParse(map['createAt'] as String)
          : null,
      syncStatus: SyncStatus.values.byName(map['syncStatus'] as String),
    );
  }

  Map<String, dynamic> _toMap(CategoryEntity category) => {
        'id': category.id,
        'serverId': category.serverId,
        'name': category.name,
        'syncedName': category.syncedName,
        'createAt': category.createAt?.toIso8601String(),
        'syncStatus': category.syncStatus.name,
      };

  @override
  Future<List<CategoryEntity>> getAll() async {
    return _box.values.map((e) => _toEntity(e as Map)).toList();
  }

  @override
  Future<CategoryEntity> insert(String name, SyncStatus status) async {
    final now = DateTime.now();
    final key = await _box.add(
      _toMap(
        CategoryEntity(
          id: 0,
          name: name,
          syncedName: name,
          createAt: now,
          syncStatus: status,
        ),
      ),
    );
    final entity = CategoryEntity(
      id: key,
      name: name,
      syncedName: name,
      createAt: now,
      syncStatus: status,
    );
    await _box.put(key, _toMap(entity));
    return entity;
  }

  @override
  Future<void> update(CategoryEntity category) async {
    await _box.put(category.id, _toMap(category));
  }

  @override
  Future<void> delete(int localId) async {
    await _box.delete(localId);
  }

  @override
  Future<CategoryEntity?> getByServerId(int serverId) async {
    for (final value in _box.values) {
      final entity = _toEntity(value as Map);
      if (entity.serverId == serverId) return entity;
    }
    return null;
  }

  @override
  Future<List<CategoryEntity>> getPending() async {
    return (await getAll()).where((e) => e.isPending).toList();
  }
}
