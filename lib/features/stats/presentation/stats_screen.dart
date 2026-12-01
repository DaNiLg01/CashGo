import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../data/stats_service.dart';
import 'bloc/stats_cubit.dart';
import 'bloc/stats_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StatsCubit>()..loadStats(),
      child: const _StatsView(),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.surfaceLight,
        title: Text(
          AppStrings.tr('statsScreen'),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? AppColors.textLight : Colors.black87),
        ),
        iconTheme: IconThemeData(color: isDark ? AppColors.textLight : Colors.black87),
      ),
      body: BlocConsumer<StatsCubit, StatsState>(
        listener: (context, state) {
          if (state is StatsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          // Загрузка
          if (state is StatsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          // Ошибка
          if (state is StatsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, style: TextStyle(color: colorScheme.onSurface)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<StatsCubit>().loadStats(),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          // Успешная загрузка
          if (state is StatsLoaded) {
            return _buildStatsContent(context, state, colorScheme, isDark);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatsContent(
      BuildContext context,
      StatsLoaded state,
      ColorScheme colorScheme,
      bool isDark,
      ) {
    if (state.categoryStats.isEmpty) {
      return Center(
        child: Text(
          AppStrings.tr('noExpenses'),
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ===== СЕГМЕНТИРОВАННЫЙ КОНТРОЛ ПЕРИОДА =====
        Card(
          color: colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: StatsPeriod.values.map((period) {
                final isSelected = state.period == period;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => context.read<StatsCubit>().changePeriod(period),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? colorScheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        period.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ===== ОБЩАЯ СУММА =====
        Card(
          color: colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  AppStrings.tr('totalForPeriod'),
                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '${state.totalAmount.toStringAsFixed(2)} ${AppStrings.getCurrencySymbol()}',
                  style: TextStyle(color: colorScheme.primary, fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ===== КРУГОВАЯ ДИАГРАММА =====
        Card(
          color: colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr('byCategories'),
                  style: TextStyle(color: colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      startDegreeOffset: -90,
                      sections: state.categoryStats.map((stat) {
                        return PieChartSectionData(
                          color: Color(stat.colorValue),
                          value: stat.totalAmount,
                          title: '${stat.percentage.toStringAsFixed(0)}%',
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Легенда
                ...state.categoryStats.map((stat) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Color(stat.colorValue),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.translateCategory(stat.categoryName),
                          style: TextStyle(color: colorScheme.onSurface, fontSize: 14),
                        ),
                      ),
                      Text(
                        '${stat.totalAmount.toStringAsFixed(0)} ${AppStrings.getCurrencySymbol()}',
                        style: TextStyle(color: colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ===== СТОЛБЧАТЫЙ ГРАФИК ПО ДНЯМ =====
        Card(
          color: colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr('byDays'),
                  style: TextStyle(color: colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: state.dailyStats.isNotEmpty
                          ? state.dailyStats.map((e) => e.totalAmount).reduce((a, b) => a > b ? a : b) * 1.2
                          : 100,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final stat = state.dailyStats[group.x.toInt()];
                            return BarTooltipItem(
                              '${DateFormat('dd.MM').format(stat.date)}\n',
                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              children: [
                                TextSpan(
                                  text: '${stat.totalAmount.toStringAsFixed(0)} ${AppStrings.getCurrencySymbol()}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < state.dailyStats.length) {
                                final date = state.dailyStats[value.toInt()].date;
                                return Text(
                                  '${date.day}.${date.month}',
                                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 10),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: state.dailyStats.asMap().entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.totalAmount,
                              color: colorScheme.primary,
                              width: 16,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}