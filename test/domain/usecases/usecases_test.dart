import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/get_expenses.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/add_expense.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/update_expense.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/delete_expense.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/reassign_expenses_category.dart';
import 'package:expense_tracker/features/expenses/domain/usecases/count_expenses_by_category.dart';
import 'package:expense_tracker/core/exceptions/app_exception.dart';

// ===== ФЕЙКОВЫЙ РЕПОЗИТОРИЙ (хранит данные в памяти) =====
class FakeExpenseRepository implements ExpenseRepository {
  final List<Expense> _expenses = [];
  int _nextId = 1;

  @override
  Future<List<Expense>> getExpenses() async => List.from(_expenses);

  @override
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> reassignExpensesCategory(int oldCategoryId, int newCategoryId) async {
    for (int i = 0; i < _expenses.length; i++) {
      if (_expenses[i].categoryId == oldCategoryId) {
        _expenses[i] = Expense(
          id: _expenses[i].id,
          title: _expenses[i].title,
          description: _expenses[i].description,
          amount: _expenses[i].amount,
          categoryId: newCategoryId,
          date: _expenses[i].date,
        );
      }
    }
  }

  @override
  Future<int> countExpensesByCategory(int categoryId) async {
    return _expenses.where((e) => e.categoryId == categoryId).length;
  }
}

// ===== Вспомогательная функция для создания тестового расхода =====
Expense createTestExpense({
  String? id,
  String title = 'Тест',
  String description = '',
  double amount = 100.0,
  int categoryId = 1,
  DateTime? date,
}) {
  return Expense(
    id: id ?? 'test_$id',
    title: title,
    description: description,
    amount: amount,
    categoryId: categoryId,
    date: date ?? DateTime(2026, 12, 1),
  );
}

// ===== ТЕСТЫ =====
void main() {
  late FakeExpenseRepository repository;

  setUp(() {
    repository = FakeExpenseRepository();
  });

  // ============================================
  // GetExpenses
  // ============================================
  group('GetExpenses', () {
    late GetExpenses useCase;

    setUp(() {
      useCase = GetExpenses(repository);
    });

    test('должен вернуть пустой список, если расходов нет', () async {
      final result = await useCase();
      expect(result, isEmpty);
    });

    test('должен вернуть все добавленные расходы', () async {
      await repository.addExpense(createTestExpense(id: '1', title: 'Кофе'));
      await repository.addExpense(createTestExpense(id: '2', title: 'Обед'));

      final result = await useCase();

      expect(result.length, 2);
      expect(result[0].title, 'Кофе');
      expect(result[1].title, 'Обед');
    });
  });

  // ============================================
  // AddExpense
  // ============================================
  group('AddExpense', () {
    late AddExpense useCase;

    setUp(() {
      useCase = AddExpense(repository);
    });

    test('должен успешно добавить расход', () async {
      final expense = createTestExpense(title: 'Кофе', amount: 150);

      await useCase(expense);

      final expenses = await repository.getExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.title, 'Кофе');
      expect(expenses.first.amount, 150);
    });

    test('должен выбросить ошибку при пустом названии', () async {
      final expense = createTestExpense(title: '');

      expect(() => useCase(expense), throwsA(isA<ValidationException>()));
    });

    test('должен выбросить ошибку при отрицательной сумме', () async {
      final expense = createTestExpense(amount: -100);

      expect(() => useCase(expense), throwsA(isA<ValidationException>()));
    });

    test('должен выбросить ошибку при сумме больше 10 000 000', () async {
      final expense = createTestExpense(amount: 15000000);

      expect(() => useCase(expense), throwsA(isA<ValidationException>()));
    });

    test('должен выбросить ошибку при нулевой сумме', () async {
      final expense = createTestExpense(amount: 0);

      expect(() => useCase(expense), throwsA(isA<ValidationException>()));
    });
  });

  // ============================================
  // UpdateExpense
  // ============================================
  group('UpdateExpense', () {
    late UpdateExpense useCase;

    setUp(() async {
      useCase = UpdateExpense(repository);
      await repository.addExpense(createTestExpense(id: '1', title: 'Старое название'));
    });

    test('должен обновить существующий расход', () async {
      final updated = createTestExpense(id: '1', title: 'Новое название', amount: 250);

      await useCase(updated);

      final expenses = await repository.getExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.title, 'Новое название');
      expect(expenses.first.amount, 250);
    });

    test('должен сохранить количество расходов при обновлении', () async {
      await repository.addExpense(createTestExpense(id: '2', title: 'Второй'));

      final updated = createTestExpense(id: '1', title: 'Обновлён');
      await useCase(updated);

      final expenses = await repository.getExpenses();
      expect(expenses.length, 2);
    });
  });

  // ============================================
  // DeleteExpense
  // ============================================
  group('DeleteExpense', () {
    late DeleteExpense useCase;

    setUp(() async {
      useCase = DeleteExpense(repository);
      await repository.addExpense(createTestExpense(id: '1'));
      await repository.addExpense(createTestExpense(id: '2'));
    });

    test('должен удалить расход по id', () async {
      await useCase('1');

      final expenses = await repository.getExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.id, '2');
    });

    test('не должен ничего делать при несуществующем id', () async {
      await useCase('несуществующий');

      final expenses = await repository.getExpenses();
      expect(expenses.length, 2);
    });
  });

  // ============================================
  // ReassignExpensesCategory
  // ============================================
  group('ReassignExpensesCategory', () {
    late ReassignExpensesCategory useCase;

    setUp(() async {
      useCase = ReassignExpensesCategory(repository);
      await repository.addExpense(createTestExpense(id: '1', categoryId: 1));
      await repository.addExpense(createTestExpense(id: '2', categoryId: 1));
      await repository.addExpense(createTestExpense(id: '3', categoryId: 2));
    });

    test('должен перенести все расходы из одной категории в другую', () async {
      await useCase(1, 5);

      final expenses = await repository.getExpenses();
      final category1 = expenses.where((e) => e.categoryId == 1).length;
      final category5 = expenses.where((e) => e.categoryId == 5).length;

      expect(category1, 0);
      expect(category5, 2);
    });

    test('не должен затрагивать расходы других категорий', () async {
      await useCase(1, 5);

      final expenses = await repository.getExpenses();
      final category2 = expenses.where((e) => e.categoryId == 2).length;

      expect(category2, 1);
    });

    test('должен корректно работать при пустом списке расходов', () async {
      // Создаём новый репозиторий без расходов
      final emptyRepo = FakeExpenseRepository();
      final emptyUseCase = ReassignExpensesCategory(emptyRepo);

      // Не должно выбросить ошибку
      await emptyUseCase(1, 5);

      final expenses = await emptyRepo.getExpenses();
      expect(expenses, isEmpty);
    });
  });

  // ============================================
  // CountExpensesByCategory
  // ============================================
  group('CountExpensesByCategory', () {
    late CountExpensesByCategory useCase;

    setUp(() async {
      useCase = CountExpensesByCategory(repository);
      await repository.addExpense(createTestExpense(id: '1', categoryId: 1));
      await repository.addExpense(createTestExpense(id: '2', categoryId: 1));
      await repository.addExpense(createTestExpense(id: '3', categoryId: 2));
    });

    test('должен вернуть правильное количество для категории 1', () async {
      final count = await useCase(1);
      expect(count, 2);
    });

    test('должен вернуть правильное количество для категории 2', () async {
      final count = await useCase(2);
      expect(count, 1);
    });

    test('должен вернуть 0 для несуществующей категории', () async {
      final count = await useCase(999);
      expect(count, 0);
    });
  });
}