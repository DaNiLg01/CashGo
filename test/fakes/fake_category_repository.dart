import 'package:expense_tracker/core/exceptions/app_exception.dart';
import 'package:expense_tracker/features/categories/data/category.dart';
import 'package:expense_tracker/features/categories/domain/repositories/category_repository.dart';

class FakeCategoryRepository implements CategoryRepository {
  final List<Category> _categories = [];
  int _nextId = 1;

  @override
  Future<List<Category>> loadCategories() async {
    return List.unmodifiable(_categories);
  }

  @override
  Future<void> addCategory(Category category) async {
    final exists = _categories.any((c) => c.name == category.name);
    if (exists) {
      throw DatabaseException('Категория с таким названием уже существует');
    }
    _categories.add(Category(
      id: _nextId.toString(),
      name: category.name,
      iconCode: category.iconCode,
      colorValue: category.colorValue,
    ));
    _nextId++;
  }

  @override
  Future<void> updateCategory(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) throw Exception('Категория не найдена');
    _categories[index] = category;
  }

  @override
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
  }

  @override
  Future<int?> getCategoryIdByName(String name) async {
    try {
      final category = _categories.firstWhere((c) => c.name == name);
      return int.tryParse(category.id);
    } catch (_) {
      return null;
    }
  }
}