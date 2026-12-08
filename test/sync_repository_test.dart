import 'package:flutter_test/flutter_test.dart';

import 'package:week7_app/core/network/api_exception.dart';
import 'package:week7_app/core/sync/sync_status.dart';
import 'package:week7_app/data/datasources/category_remote_datasource.dart';
import 'package:week7_app/data/local/category_local_source.dart';
import 'package:week7_app/data/models/category_model.dart';
import 'package:week7_app/data/repositories/category_repository_impl.dart';
import 'package:week7_app/domain/entities/category_entity.dart';

/// In-memory fake of the local source.
class FakeLocalSource implements CategoryLocalSource {
  final List<CategoryEntity> items = [];
  int _nextId = 1;

  @override
  Future<List<CategoryEntity>> getAll() async => List.of(items);

  @override
  Future<CategoryEntity> insert(String name, SyncStatus status) async {
    final entity = CategoryEntity(
      id: _nextId++,
      name: name,
      syncedName: name,
      createAt: DateTime.now(),
      syncStatus: status,
    );
    items.add(entity);
    return entity;
  }

  @override
  Future<void> update(CategoryEntity category) async {
    final index = items.indexWhere((e) => e.id == category.id);
    if (index != -1) items[index] = category;
  }

  @override
  Future<void> delete(int localId) async {
    items.removeWhere((e) => e.id == localId);
  }

  @override
  Future<CategoryEntity?> getByServerId(int serverId) async {
    for (final item in items) {
      if (item.serverId == serverId) return item;
    }
    return null;
  }

  @override
  Future<List<CategoryEntity>> getPending() async =>
      items.where((e) => e.isPending).toList();
}

/// In-memory fake of the remote data source with an online switch.
class FakeRemoteDataSource implements CategoryRemoteDataSource {
  final List<CategoryModel> serverItems = [];
  int _nextServerId = 100;
  bool online = true;
  bool failNextCreateWith400 = false;

  void _guard() {
    if (!online) throw const ApiException('No internet connection.');
  }

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    _guard();
    return List.of(serverItems);
  }

  @override
  Future<CategoryModel> createCategory(String name) async {
    _guard();
    if (failNextCreateWith400) {
      failNextCreateWith400 = false;
      throw const ApiException('Validation failed.', statusCode: 400);
    }
    final created = CategoryModel.fromJson({
      'id': _nextServerId++,
      'name': name,
      'createAt': null,
    });
    serverItems.add(created);
    return created;
  }

  @override
  Future<CategoryModel> updateCategory(int id, String name) async {
    _guard();
    final index = serverItems.indexWhere((e) => e.serverId == id);
    if (index == -1) {
      throw const ApiException('Not found.', statusCode: 404);
    }
    final updated = CategoryModel.fromJson({
      'id': id,
      'name': name,
      'createAt': null,
    });
    serverItems[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteCategory(int id) async {
    _guard();
    serverItems.removeWhere((e) => e.serverId == id);
  }
}

void main() {
  group('CategoryRepositoryImpl (offline-first sync)', () {
    test('create while offline stays pending, then sync pushes it', () async {
      final local = FakeLocalSource();
      final remote = FakeRemoteDataSource()..online = false;
      final repo = CategoryRepositoryImpl(remote, local);

      final created = await repo.createCategory('Offline Cat');
      expect(created.syncStatus, SyncStatus.pendingCreate);
      expect(remote.serverItems, isEmpty);

      remote.online = true;
      await repo.sync();

      final after = await repo.getCategories();
      expect(after.single.syncStatus, SyncStatus.synced);
      expect(after.single.serverId, isNotNull);
      expect(remote.serverItems.single.name, 'Offline Cat');
    });

    test('pull merges server items into local storage', () async {
      final local = FakeLocalSource();
      final remote = FakeRemoteDataSource();
      remote.serverItems.add(
        CategoryModel.fromJson({
          'id': 55,
          'name': 'Server Cat',
          'createAt': null,
        }),
      );
      final repo = CategoryRepositoryImpl(remote, local);

      await repo.sync();

      final items = await repo.getCategories();
      expect(items.single.name, 'Server Cat');
      expect(items.single.syncStatus, SyncStatus.synced);
      expect(items.single.serverId, 55);
    });

    test('4xx on create rolls back the local record', () async {
      final local = FakeLocalSource();
      final remote = FakeRemoteDataSource()..failNextCreateWith400 = true;
      final repo = CategoryRepositoryImpl(remote, local);

      await repo.createCategory('Bad Cat');

      expect(await repo.getCategories(), isEmpty);
    });

    test('deleteLocalOnly removes locally but keeps the server copy', () async {
      final local = FakeLocalSource();
      final remote = FakeRemoteDataSource();
      final repo = CategoryRepositoryImpl(remote, local);

      final created = await repo.createCategory('To Keep');
      expect(created.syncStatus, SyncStatus.synced);

      await repo.deleteLocalOnly(created.id);

      expect(await repo.getCategories(), isEmpty);
      expect(remote.serverItems.single.name, 'To Keep');
    });
  });
}
