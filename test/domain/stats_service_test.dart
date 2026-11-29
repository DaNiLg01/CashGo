import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/features/expenses/domain/entities/expense.dart';
import 'package:expense_tracker/features/categories/data/category.dart';
import 'package:expense_tracker/features/stats/data/stats_service.dart';

void main() {
  // ✅ Тестовые категории (без БД!)
  final testCategories = [
    Category(id: '1', name: 'Еда', iconCode: 'restaurant', colorValue: 0xFF3D5A80),
    Category(id: '2', name: 'Транспорт', iconCode: 'directions_car', colorValue: 0xFF4CAF50),
  ];

  group('StatsService Unit Tests', () {

    test('getCategoryStats должен вернуть пустой список для пустых расходов', () async {
      final expenses = <Expense>[];
      final stats = await StatsService.getCategoryStats(expenses, testCategories, null, null);
      expect(stats, isEmpty);
    });

    test('getDailyStats должен корректно группировать расходы по датам', () async {
      final expenses = [
        Expense(id: '1', title: 'Кофе', description: '', amount: 150.0, categoryId: 1, date: DateTime(2023, 10, 25)),
        Expense(id: '2', title: 'Обед', description: '', amount: 300.0, categoryId: 1, date: DateTime(2023, 10, 25)),
        Expense(id: '3', title: 'Кино', description: '', amount: 500.0, categoryId: 2, date: DateTime(2023, 10, 26)),
      ];

      final dailyStats = await StatsService.getDailyStats(expenses, null, null);

      expect(dailyStats.length, 2);
      expect(dailyStats[0].totalAmount, 450.0);
      expect(dailyStats[0].count, 2);
      expect(dailyStats[1].totalAmount, 500.0);
      expect(dailyStats[1].count, 1);
    });

    test('getCategoryStats должен корректно считать процент от общей суммы', () async {
      final expenses = [
        Expense(id: '1', title: 'Еда', description: '', amount: 750.0, categoryId: 1, date: DateTime(2023, 10, 25)),
        Expense(id: '2', title: 'Транспорт', description: '', amount: 250.0, categoryId: 2, date: DateTime(2023, 10, 25)),
      ];

      final stats = await StatsService.getCategoryStats(expenses, testCategories, null, null);

      expect(stats.length, 2);

      final foodStats = stats.firstWhere((s) => s.categoryName == 'Еда');
      final transportStats = stats.firstWhere((s) => s.categoryName == 'Транспорт');

      expect(foodStats.percentage, 75.0);
      expect(transportStats.percentage, 25.0);
    });

    test('getCategoryStats должен фильтровать по периоду дат', () async {
      final expenses = [
        Expense(id: '1', title: 'Октябрь', description: '', amount: 100.0, categoryId: 1, date: DateTime(2023, 10, 25)),
        Expense(id: '2', title: 'Ноябрь', description: '', amount: 200.0, categoryId: 1, date: DateTime(2023, 11, 5)),
      ];

      final stats = await StatsService.getCategoryStats(
        expenses,
        testCategories,
        DateTime(2023, 11, 1),
        DateTime(2023, 11, 30),
      );

      expect(stats.length, 1);
      expect(stats.first.totalAmount, 200.0);
    });

    test('getDailyStats должен вернуть пустой список для пустых расходов', () async {
      final expenses = <Expense>[];
      final dailyStats = await StatsService.getDailyStats(expenses, null, null);
      expect(dailyStats, isEmpty);
    });
  });
}