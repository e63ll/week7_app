import '../repositories/category_repository.dart';

/// Use case: remove a category from the phone only (server copy is kept).
class DeleteLocalCategoryUseCase {
  final CategoryRepository repository;

  DeleteLocalCategoryUseCase(this.repository);

  Future<void> call(int id) => repository.deleteLocalOnly(id);
}
