import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

/// Use case: rename an existing category.
class UpdateCategoryUseCase {
  final CategoryRepository repository;

  UpdateCategoryUseCase(this.repository);

  Future<CategoryEntity> call(int id, String name) =>
      repository.updateCategory(id, name);
}
