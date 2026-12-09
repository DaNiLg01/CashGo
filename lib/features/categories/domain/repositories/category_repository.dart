import '../../data/category.dart';

/// Абстракция репозитория категорий.
/// Позволяет подменять реализацию в тестах (Fake vs реальная БД).
abstract class CategoryRepository {
  Future<List<Category>> loadCategories();
  Future<void> addCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String id);
  Future<int?> getCategoryIdByName(String name);
}