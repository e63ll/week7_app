import '../../core/sync/sync_status.dart';

/// Domain entity representing a category (offline-first aware).
///
/// - [id] is the LOCAL id (Drift auto-increment / Hive key).
/// - [serverId] is the id assigned by the server (null until first push).
/// - [syncedName] is the last name known to the server (used for rollback).
/// - [syncStatus] tracks whether the record matches the server.
class CategoryEntity {
  final int id;
  final int? serverId;
  final String name;
  final String syncedName;
  final DateTime? createAt;
  final SyncStatus syncStatus;

  const CategoryEntity({
    required this.id,
    this.serverId,
    required this.name,
    required this.syncedName,
    this.createAt,
    this.syncStatus = SyncStatus.synced,
  });

  bool get isPending => syncStatus != SyncStatus.synced;

  CategoryEntity copyWith({
    int? id,
    int? serverId,
    String? name,
    String? syncedName,
    DateTime? createAt,
    SyncStatus? syncStatus,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      name: name ?? this.name,
      syncedName: syncedName ?? this.syncedName,
      createAt: createAt ?? this.createAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
