import '../../core/sync/sync_status.dart';
import '../../domain/entities/category_entity.dart';

/// Data-layer model extending the domain entity with JSON (de)serialization.
/// Matches the API shape: { "id": 1, "name": "...", "createAt": "..." }
/// (the JSON id is the SERVER id).
class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    super.serverId,
    required super.name,
    String? syncedName,
    super.createAt,
    super.syncStatus = SyncStatus.synced,
  }) : super(syncedName: syncedName ?? name);

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final serverId = json['id'] as int;
    final name = json['name'] as String;
    return CategoryModel(
      id: serverId,
      serverId: serverId,
      name: name,
      syncedName: name,
      createAt: json['createAt'] != null
          ? DateTime.tryParse(json['createAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
