import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Use Case: Обновить расход
class UpdateExpense {
  final ExpenseRepository repository;

  UpdateExpense(this.repository);

  Future<void> call(Expense expense) async {
    await repository.updateExpense(expense);
  }
}