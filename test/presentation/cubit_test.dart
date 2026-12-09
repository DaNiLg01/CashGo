import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/core/di/service_locator.dart';
import 'package:expense_tracker/features/categories/data/category.dart';
import 'package:expense_tracker/features/categories/presentation/bloc/category_cubit.dart';
import 'package:expense_tracker/features/categories/presentation/bloc/categories_state.dart';
import 'package:expense_tracker/features/categories/domain/repositories/category_repository.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/count_expenses_by_category.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/reassign_expenses_category.dart';
import 'package:expense_tracker/features/stats/presentation/bloc/stats_cubit.dart';
import 'package:expense_tracker/features/stats/presentation/bloc/stats_state.dart';
import '../fakes/fake_category_repository.dart';
import '../fakes/fake_expense_repository.dart';

void main() {
  group('CategoryCubit (с FakeCategoryRepository)', () {
    late FakeCategoryRepository fakeCategoryRepo;
    late CategoryCubit cubit;

    setUp(() {
      fakeCategoryRepo = FakeCategoryRepository();
      cubit = CategoryCubit(fakeCategoryRepo);

      // Создаём реальные Use Cases с фейковым репозиторием
      final fakeExpenseRepo = FakeExpenseRepository();
      getIt.reset();
      getIt.registerFactory<CountExpensesByCategory>(
            () => CountExpensesByCategory(fakeExpenseRepo),
      );
      getIt.registerFactory<ReassignExpensesCategory>(
            () => ReassignExpensesCategory(fakeExpenseRepo),
      );
    });

    tearDown(() async {
      await cubit.close();
      getIt.reset();
    });

    test('начальное состояние — CategoriesInitial', () {
      expect(cubit.state, isA<CategoriesInitial>());
    });

    test('loadCategories эмитит CategoriesLoaded с пустым списком', () async {
      await cubit.loadCategories();

      expect(cubit.state, isA<CategoriesLoaded>());
      final state = cubit.state as CategoriesLoaded;
      expect(state.categories, isEmpty);
    });

    test('addCategory с уникальным именем эмитит CategorySaved', () async {
      final category = Category(
        name: 'Тест',
        iconCode: 'restaurant',
        colorValue: 0xFF3D5A80,
      );

      await cubit.addCategory(category);

      expect(cubit.state, isA<CategorySaved>());
      final state = cubit.state as CategorySaved;
      expect(state.categories.length, 1);
      expect(state.categories.first.name, 'Тест');
    });

    test('addCategory с дубликатом эмитит CategoriesError (TC-07)', () async {
      final category = Category(
        name: 'Еда',
        iconCode: 'restaurant',
        colorValue: 0xFF3D5A80,
      );

      await cubit.addCategory(category);
      await cubit.addCategory(category); // дубликат

      expect(cubit.state, isA<CategoriesError>());
    });

    test('loadCategories после addCategory показывает обновлённый список', () async {
      await cubit.addCategory(Category(
        name: 'Транспорт',
        iconCode: 'directions_car',
        colorValue: 0xFF4CAF50,
      ));

      await cubit.loadCategories();

      final state = cubit.state as CategoriesLoaded;
      expect(state.categories.length, 1);
      expect(state.categories.first.name, 'Транспорт');
    });

    test('getExpensesCount возвращает 0 (фейковый Use Case)', () async {
      final category = Category(
        name: 'Тест',
        iconCode: 'home',
        colorValue: 0xFF4CAF50,
      );
      await cubit.addCategory(category);
      final saved = cubit.state as CategorySaved;
      final created = saved.categories.first;

      final count = await cubit.getExpensesCount(created.id);

      expect(count, 0);
    });
  });

  group('StatsCubit (с Fake-репозиториями)', () {
    late FakeExpenseRepository fakeExpenseRepo;
    late FakeCategoryRepository fakeCategoryRepo;
    late StatsCubit cubit;

    setUp(() {
      fakeExpenseRepo = FakeExpenseRepository();
      fakeCategoryRepo = FakeCategoryRepository();
      cubit = StatsCubit(fakeExpenseRepo, fakeCategoryRepo);
    });

    tearDown(() async {
      await cubit.close();
    });

    test('начальное состояние — StatsInitial', () {
      expect(cubit.state, isA<StatsInitial>());
    });

    test('loadStats с пустыми данными эмитит StatsLoaded', () async {
      await cubit.loadStats();

      expect(cubit.state, isA<StatsLoaded>());
      final state = cubit.state as StatsLoaded;
      expect(state.categoryStats, isEmpty);
      expect(state.dailyStats, isEmpty);
      expect(state.totalAmount, 0);
      expect(state.period, StatsPeriod.week);
    });

    test('changePeriod(month) меняет период', () async {
      await cubit.changePeriod(StatsPeriod.month);

      expect(cubit.state, isA<StatsLoaded>());
      final state = cubit.state as StatsLoaded;
      expect(state.period, StatsPeriod.month);
    });

    test('changePeriod(week) после month возвращает неделю', () async {
      await cubit.changePeriod(StatsPeriod.month);
      await cubit.changePeriod(StatsPeriod.week);

      final state = cubit.state as StatsLoaded;
      expect(state.period, StatsPeriod.week);
    });

    test('StatsPeriod.label возвращает правильные строки', () {
      expect(StatsPeriod.week.label, 'Неделя');
      expect(StatsPeriod.month.label, 'Месяц');
      expect(StatsPeriod.custom.label, 'Произвольный');
    });
  });
}