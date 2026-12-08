import '../repositories/category_repository.dart';

/// Use case: delete a category.
class DeleteCategoryUseCase {
  final CategoryRepository repository;

  DeleteCategoryUseCase(this.repository);

  Future<void> call(int id) => repository.deleteCategory(id);
}
