import '../repositories/category_repository.dart';

/// Use case: run the two-phase offline-first sync (push + pull & merge).
class SyncCategoriesUseCase {
  final CategoryRepository repository;

  SyncCategoriesUseCase(this.repository);

  Future<void> call() => repository.sync();
}
