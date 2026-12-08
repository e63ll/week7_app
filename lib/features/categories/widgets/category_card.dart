import 'package:flutter/material.dart';

import '../../../core/sync/sync_status.dart';
import '../../../domain/entities/category_entity.dart';

/// Single category row with a sync-status badge and edit / delete actions.
///
/// Badge colors: green = synced, yellow = pending, blue = syncing.
class CategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final bool isSyncing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CategoryCard({
    super.key,
    required this.category,
    required this.isSyncing,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.folder)),
        title: Text(category.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (category.createAt != null)
              Text(
                'Created: ${category.createAt!.toLocal().toString().split(' ').first}',
              ),
            const SizedBox(height: 4),
            _syncBadge(),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _syncBadge() {
    if (category.syncStatus == SyncStatus.synced) {
      return const Chip(
        avatar: Icon(Icons.check_circle, size: 16, color: Colors.green),
        label: Text('Synced'),
        visualDensity: VisualDensity.compact,
      );
    }
    if (isSyncing) {
      return const Chip(
        avatar: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text('Syncing'),
        visualDensity: VisualDensity.compact,
      );
    }
    return const Chip(
      avatar: Icon(Icons.schedule, size: 16, color: Colors.orange),
      label: Text('Pending'),
      visualDensity: VisualDensity.compact,
    );
  }
}
