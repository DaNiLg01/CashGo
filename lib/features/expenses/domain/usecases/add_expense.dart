import '../../../../core/exceptions/app_exception.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

/// Use Case: Добавить расход с валидацией
class AddExpense {
  final ExpenseRepository repository;

  AddExpense(this.repository);

  Future<void> call(Expense expense) async {
    // ✅ Бизнес-правила в Domain слое
    if (expense.title.trim().isEmpty) {
      throw const ValidationException('Название не может быть пустым');
    }
    if (expense.amount <= 0) {
      throw const ValidationException('Сумма должна быть положительной');
    }
    if (expense.amount > 10000000) {
      throw const ValidationException('Сумма превышает максимальный лимит');
    }

    await repository.addExpense(expense);
  }
}