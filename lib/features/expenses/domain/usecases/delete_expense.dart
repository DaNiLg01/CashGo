import '../repositories/expense_repository.dart';

/// Use Case: Удалить расход
class DeleteExpense {
  final ExpenseRepository repository;

  DeleteExpense(this.repository);

  Future<void> call(String id) async {
    await repository.deleteExpense(id);
  }
}