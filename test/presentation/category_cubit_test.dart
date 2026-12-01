import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/di/service_locator.dart';
import 'package:expense_tracker/features/categories/data/category.dart';
import 'package:expense_tracker/features/categories/data/category_service.dart';
import 'package:expense_tracker/features/categories/presentation/bloc/category_cubit.dart';
import 'package:expense_tracker/features/categories/presentation/bloc/categories_state.dart';
import 'package:expense_tracker/features/expenses/data/services/storage_service.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/count_expenses_by_category.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/reassign_expenses_category.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    CategoryService.init(db);
    StorageService.init(db);

    getIt.reset();
    getIt.registerSingleton<AppDatabase>(db);
    getIt.registerSingleton<StorageService>(StorageService());
    getIt.registerSingleton<CategoryService>(CategoryService());
    getIt.registerSingleton<ExpenseRepository>(ExpenseRepositoryImpl());
    getIt.registerFactory<CountExpensesByCategory>(
          () => CountExpensesByCategory(getIt<ExpenseRepository>()),
    );
    getIt.registerFactory<ReassignExpensesCategory>(
          () => ReassignExpensesCategory(getIt<ExpenseRepository>()),
    );
  });

  tearDown(() async {
    await db.close();
    getIt.reset();
  });

  group('CategoryCubit', () {
    late CategoryCubit cubit;

    setUp(() {
      cubit = CategoryCubit();
    });

    tearDown(() async {
      await cubit.close();
    });

    test('начальное состояние — CategoriesInitial', () {
      expect(cubit.state, isA<CategoriesInitial>());
    });

    test('loadCategories эмитит CategoriesLoaded', () async {
      await cubit.loadCategories();

      expect(cubit.state, isA<CategoriesLoaded>(), reason: cubit.state.toString());
      final state = cubit.state as CategoriesLoaded;
      expect(state.categories, isNotEmpty);
    });

    test('addCategory с уникальным именем эмитит CategorySaved', () async {
      final newCategory = Category(
        name: 'ТестКатегория',
        iconCode: 'restaurant',
        colorValue: 0xFF3D5A80,
      );

      await cubit.addCategory(newCategory);

      expect(cubit.state, isA<CategorySaved>(), reason: cubit.state.toString());
      final state = cubit.state as CategorySaved;
      expect(state.categories.any((c) => c.name == 'ТестКатегория'), isTrue);
    });

    test('addCategory с дубликатом эмитит CategoriesError (TC-07)', () async {
      final first = Category(
        name: 'Уникальная',
        iconCode: 'restaurant',
        colorValue: 0xFF3D5A80,
      );
      await cubit.addCategory(first);

      final duplicate = Category(
        name: 'Уникальная',
        iconCode: 'home',
        colorValue: 0xFF4CAF50,
      );
      await cubit.addCategory(duplicate);

      expect(cubit.state, isA<CategoriesError>(), reason: cubit.state.toString());
    });

    // ✅ УПРОЩЁННЫЙ ТЕСТ: проверяем только загрузку после добавления
    test('после addCategory список категорий обновляется', () async {
      await cubit.loadCategories();
      final initialCount = (cubit.state as CategoriesLoaded).categories.length;

      final newCat = Category(
        name: 'Новая_${DateTime.now().millisecondsSinceEpoch}',
        iconCode: 'home',
        colorValue: 0xFF4CAF50,
      );
      await cubit.addCategory(newCat);

      expect(cubit.state, isA<CategorySaved>());
      final finalCount = (cubit.state as CategorySaved).categories.length;
      expect(finalCount, initialCount + 1);
    });

    test('getExpensesCount возвращает 0 для новой категории', () async {
      final newCat = Category(
        name: 'БезРасходов',
        iconCode: 'home',
        colorValue: 0xFF4CAF50,
      );
      await cubit.addCategory(newCat);
      final saved = cubit.state as CategorySaved;
      final created = saved.categories.firstWhere((c) => c.name == 'БезРасходов');

      final count = await cubit.getExpensesCount(created.id);

      expect(count, 0);
    });
  });
}