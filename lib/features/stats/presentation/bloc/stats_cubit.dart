import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../expenses/data/services/storage_service.dart';
import '../../../categories/data/category_service.dart';
import '../../data/stats_service.dart';
import 'stats_state.dart';

class StatsCubit extends Cubit<StatsState> {
  StatsCubit() : super(const StatsInitial());

  StatsPeriod _currentPeriod = StatsPeriod.week;

  /// Загрузить статистику
  Future<void> loadStats() async {
    try {
      emit(const StatsInitial());

      final expenses = await StorageService.loadExpenses();
      final categories = await CategoryService.loadCategories();

      // Вычисляем даты начала и конца периода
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
        // Для произвольного периода можно добавить выбор дат через UI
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

  /// Сменить период
  Future<void> changePeriod(StatsPeriod period) async {
    _currentPeriod = period;
    await loadStats();
  }

  /// Получить текущий период
  StatsPeriod get currentPeriod => _currentPeriod;
}