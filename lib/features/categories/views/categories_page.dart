import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/category_controller.dart';
import '../widgets/category_card.dart';
import '../widgets/category_dialog.dart';

/// Categories screen — offline-first CRUD with sync badges, a statistics
/// bar, pull-to-refresh and the dual delete dialog.
/// Protected by [AuthGuardMiddleware].
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CategoryController>();
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: auth.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          _statsBar(controller),
          Expanded(child: _body(controller)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(controller),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Statistics bar: synced / pending counts + manual sync button.
  Widget _statsBar(CategoryController controller) {
    return Obx(
      () => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: Theme.of(Get.context!).colorScheme.surfaceContainerHighest,
        child: Row(
          children: [
            const Icon(Icons.cloud_done, color: Colors.green, size: 20),
            const SizedBox(width: 6),
            Text('${controller.syncedCount} synced'),
            const SizedBox(width: 16),
            const Icon(Icons.schedule, color: Colors.orange, size: 20),
            const SizedBox(width: 6),
            Text('${controller.pendingCount} pending'),
            const Spacer(),
            if (controller.isSyncing.value)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              IconButton(
                icon: const Icon(Icons.sync),
                tooltip: 'Sync now',
                onPressed: controller.sync,
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(CategoryController controller) {
    return Obx(() {
      // Loading state
      if (controller.isLoading.value && controller.categories.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      // Error state
      if (controller.errorMessage.value != null &&
          controller.categories.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                controller.errorMessage.value!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: controller.loadCategories,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      // Empty state
      if (controller.categories.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_open, size: 64),
              const SizedBox(height: 16),
              const Text('No categories yet.'),
              const SizedBox(height: 8),
              const Text('Tap + to add your first category.'),
            ],
          ),
        );
      }

      // Data state (with pull-to-refresh)
      return RefreshIndicator(
        onRefresh: controller.refreshCategories,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            return Obx(
              () => CategoryCard(
                category: category,
                isSyncing: controller.isSyncing.value,
                onEdit: () => _showEditDialog(
                  controller,
                  category.id,
                  category.name,
                ),
                onDelete: () => _showDeleteDialog(
                  controller,
                  category.id,
                  category.name,
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Future<void> _showAddDialog(CategoryController controller) async {
    final name = await Get.dialog<String>(
      const CategoryDialog(title: 'Add Category'),
    );
    if (name != null && name.isNotEmpty) {
      await controller.addCategory(name);
    }
  }

  Future<void> _showEditDialog(
    CategoryController controller,
    int id,
    String currentName,
  ) async {
    final name = await Get.dialog<String>(
      CategoryDialog(title: 'Edit Category', initialName: currentName),
    );
    if (name != null && name.isNotEmpty) {
      await controller.editCategory(id, name);
    }
  }

  /// Dual delete dialog: remove from the phone only, or delete permanently.
  Future<void> _showDeleteDialog(
    CategoryController controller,
    int id,
    String name,
  ) async {
    final choice = await Get.dialog<String>(
      AlertDialog(
        title: Text('Delete "$name"?'),
        content: const Text('Choose how to delete this category:'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: 'local'),
            child: const Text('Phone only'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: 'permanent'),
            child: const Text('Delete permanently'),
          ),
        ],
      ),
    );
    if (choice == 'local') {
      await controller.removeLocalOnly(id);
    } else if (choice == 'permanent') {
      await controller.removeCategory(id);
    }
  }
}
