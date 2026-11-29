import '../repositories/expense_repository.dart';

/// Use Case: Подсчитать количество расходов в категории
class CountExpensesByCategory {
  final ExpenseRepository repository;

  CountExpensesByCategory(this.repository);

  Future<int> call(int categoryId) async {
    return repository.countExpensesByCategory(categoryId);
  }
}