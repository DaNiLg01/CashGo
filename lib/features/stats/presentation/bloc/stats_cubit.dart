import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../data/stats_service.dart';
import 'stats_state.dart';

class StatsCubit extends Cubit<StatsState> {
  final ExpenseRepository _expenseRepository;
  final CategoryRepository _categoryRepository;

  StatsCubit(this._expenseRepository, this._categoryRepository)
      : super(const StatsInitial());

  StatsPeriod _currentPeriod = StatsPeriod.week;

  Future<void> loadStats() async {
    try {
      emit(const StatsInitial());

      final expenses = await _expenseRepository.getExpenses();
      final categories = await _categoryRepository.loadCategories();

      final now = DateTime.now();
      DateTime? startDate;
      DateTime? endDate;

      switch (_currentPeriod) {
        case StatsPeriod.week:
          startDate = now.subtract(const Duration(days: 7));
          endDate = now;
          break;
        case StatsPeriod.month:
          startDate = DateTime(now.year, now.month, 1);
          endDate = now;
          break;
        case StatsPeriod.custom:
          startDate = null;
          endDate = null;
          break;
      }

      final categoryStats = await StatsService.getCategoryStats(
        expenses,
        categories,
        startDate,
        endDate,
      );

      final dailyStats = await StatsService.getDailyStats(
        expenses,
        startDate,
        endDate,
      );

      final totalAmount = categoryStats.fold(0.0, (sum, stat) => sum + stat.totalAmount);

      emit(StatsLoaded(
        categoryStats: categoryStats,
        dailyStats: dailyStats,
        totalAmount: totalAmount,
        period: _currentPeriod,
      ));
    } catch (e) {
      emit(StatsError('Не удалось загрузить статистику: $e'));
    }
  }

  Future<void> changePeriod(StatsPeriod period) async {
    _currentPeriod = period;
    await loadStats();
  }

  StatsPeriod get currentPeriod => _currentPeriod;
}