import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

/// Use case: fetch all categories.
class GetCategoriesUseCase {
  final CategoryRepository repository;

  GetCategoriesUseCase(this.repository);

  Future<List<CategoryEntity>> call() => repository.getCategories();
}
