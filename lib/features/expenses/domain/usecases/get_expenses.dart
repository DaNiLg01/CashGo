import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Use Case: Получить все расходы
class GetExpenses {
  final ExpenseRepository repository;

  GetExpenses(this.repository);

  Future<List<Expense>> call() async {
    return repository.getExpenses();
  }
}