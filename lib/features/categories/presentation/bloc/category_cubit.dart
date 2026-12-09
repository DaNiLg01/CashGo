import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/exceptions/app_exception.dart';
import '../../../expenses/domain/usecases/count_expenses_by_category.dart';
import '../../../expenses/domain/usecases/reassign_expenses_category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../data/category.dart';
import 'categories_state.dart';

class CategoryCubit extends Cubit<CategoriesState> {
  final CategoryRepository _categoryRepository;

  CategoryCubit(this._categoryRepository) : super(const CategoriesInitial());

  /// Загрузить все категории
  Future<void> loadCategories() async {
    try {
      emit(const CategoriesInitial());
      final categories = await _categoryRepository.loadCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError('Не удалось загрузить категории: $e'));
    }
  }

  /// Добавить новую категорию
  Future<void> addCategory(Category category) async {
    try {
      await _categoryRepository.addCategory(category);
      final categories = await _categoryRepository.loadCategories();
      emit(CategorySaved(categories));
    } on DatabaseException catch (e) {
      emit(CategoriesError(e.message));
    } catch (e) {
      emit(CategoriesError('Не удалось добавить категорию: $e'));
    }
  }

  /// Обновить существующую категорию
  Future<void> updateCategory(Category category) async {
    try {
      await _categoryRepository.updateCategory(category);
      final categories = await _categoryRepository.loadCategories();
      emit(CategorySaved(categories));
    } on DatabaseException catch (e) {
      emit(CategoriesError(e.message));
    } catch (e) {
      emit(CategoriesError('Не удалось обновить категорию: $e'));
    }
  }

  /// Удалить категорию (с переносом расходов в "Другое")
  Future<void> deleteCategory(String id) async {
    try {
      final intId = int.tryParse(id) ?? 0;

      // Проверяем, есть ли расходы в этой категории
      final count = await getIt<CountExpensesByCategory>().call(intId);

      if (count > 0) {
        // Находим категорию "Другое"
        final categories = await _categoryRepository.loadCategories();
        final otherCategory = categories.firstWhere(
              (c) => c.name == 'Другое',
          orElse: () => categories.last,
        );

        // Переносим расходы
        await getIt<ReassignExpensesCategory>().call(intId, int.parse(otherCategory.id));
      }

      // Удаляем категорию
      await _categoryRepository.deleteCategory(id);
      final categories = await _categoryRepository.loadCategories();
      emit(CategoryDeleted(categories));
    } catch (e) {
      emit(CategoriesError('Не удалось удалить категорию: $e'));
    }
  }

  /// Получить количество расходов в категории (для диалога подтверждения)
  Future<int> getExpensesCount(String categoryId) async {
    try {
      return await getIt<CountExpensesByCategory>().call(int.parse(categoryId));
    } catch (e) {
      return 0;
    }
  }
}