import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/expenses/domain/repositories/expense_repository.dart';

/// Фейковая реализация ExpenseRepository для тестов.
class FakeExpenseRepository implements ExpenseRepository {
  final List<Expense> _expenses = [];

  @override
  Future<List<Expense>> getExpenses() async {
    return List.unmodifiable(_expenses);
  }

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
    // В фейке просто помечаем, что метод был вызван
    // Реальная логика переноса не нужна для тестов Cubit
  }

  @override
  Future<int> countExpensesByCategory(int categoryId) async {
    // Возвращаем 0 — расходов в фейке нет по умолчанию
    return 0;
  }
}