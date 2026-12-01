import '../../data/stats_service.dart';

/// Состояния экрана статистики
abstract class StatsState {
  const StatsState();
}

/// Начальное состояние (загрузка)
class StatsInitial extends StatsState {
  const StatsInitial();
}

/// Статистика загружена
class StatsLoaded extends StatsState {
  final List<CategoryStats> categoryStats;
  final List<DailyStats> dailyStats;
  final double totalAmount;
  final StatsPeriod period;

  const StatsLoaded({
    required this.categoryStats,
    required this.dailyStats,
    required this.totalAmount,
    required this.period,
  });
}

/// Ошибка при загрузке
class StatsError extends StatsState {
  final String message;

  const StatsError(this.message);
}

/// Период для статистики
enum StatsPeriod {
  week,
  month,
  custom,
}

/// Расширение для получения текста периода
extension StatsPeriodExtension on StatsPeriod {
  String get label {
    switch (this) {
      case StatsPeriod.week:
        return 'Неделя';
      case StatsPeriod.month:
        return 'Месяц';
      case StatsPeriod.custom:
        return 'Произвольный';
    }
  }
}