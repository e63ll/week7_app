import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

/// Use case: create a new category.
class CreateCategoryUseCase {
  final CategoryRepository repository;

  CreateCategoryUseCase(this.repository);

  Future<CategoryEntity> call(String name) => repository.createCategory(name);
}
