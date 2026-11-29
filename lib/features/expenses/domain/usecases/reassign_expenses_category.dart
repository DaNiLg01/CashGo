import '../repositories/expense_repository.dart';

/// Use Case: Перенести все расходы из одной категории в другую
class ReassignExpensesCategory {
  final ExpenseRepository repository;

  ReassignExpensesCategory(this.repository);

  Future<void> call(int oldCategoryId, int newCategoryId) async {
    await repository.reassignExpensesCategory(oldCategoryId, newCategoryId);
  }
}