import '../../domain/repositories/category_repository.dart';
import '../category.dart';
import '../category_service.dart';

/// Реализация CategoryRepository через CategoryService.
class CategoryRepositoryImpl implements CategoryRepository {
  @override
  Future<List<Category>> loadCategories() {
    return CategoryService.loadCategories();
  }

  @override
  Future<void> addCategory(Category category) {
    return CategoryService.addCategory(category);
  }

  @override
  Future<void> updateCategory(Category category) {
    return CategoryService.updateCategory(category);
  }

  @override
  Future<void> deleteCategory(String id) {
    return CategoryService.deleteCategory(id);
  }

  @override
  Future<int?> getCategoryIdByName(String name) {
    return CategoryService.getCategoryIdByName(name);
  }
}