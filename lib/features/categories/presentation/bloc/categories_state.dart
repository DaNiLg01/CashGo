import '../../data/category.dart';

/// Состояния экрана категорий
abstract class CategoriesState {
  const CategoriesState();
}

/// Начальное состояние (загрузка)
class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

/// Категории загружены
class CategoriesLoaded extends CategoriesState {
  final List<Category> categories;

  const CategoriesLoaded(this.categories);
}

/// Ошибка при загрузке/операции
class CategoriesError extends CategoriesState {
  final String message;

  const CategoriesError(this.message);
}

/// Категория добавлена/обновлена
class CategorySaved extends CategoriesState {
  final List<Category> categories;

  const CategorySaved(this.categories);
}

/// Категория удалена
class CategoryDeleted extends CategoriesState {
  final List<Category> categories;

  const CategoryDeleted(this.categories);
}