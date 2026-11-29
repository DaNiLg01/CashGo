import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../expenses/domain/entities/expense.dart';
import '../../expenses/data/services/storage_service.dart';
import '../../categories/data/category.dart';
import '../../categories/data/category_service.dart';
import '../data/stats_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  List<CategoryStats> _categoryStats = [];
  List<DailyStats> _dailyStats = [];
  double _totalAmount = 0.0;
  bool _isLoading = true;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final expenses = await StorageService.loadExpenses();
      final categories = await CategoryService.loadCategories();

      final categoryStats = await StatsService.getCategoryStats(expenses, categories, null, null);
      final dailyStats = await StatsService.getDailyStats(expenses, null, null);

      setState(() {
        _categoryStats = categoryStats;
        _dailyStats = dailyStats;
        _totalAmount = categoryStats.fold(0.0, (sum, stat) => sum + stat.totalAmount);
      });
    } catch (e) {
      debugPrint('Ошибка загрузки статистики: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categoryStats.isEmpty
          ? Center(child: Text(AppStrings.tr('noExpenses'), style: TextStyle(color: colorScheme.onSurfaceVariant)))
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                    '${_totalAmount.toStringAsFixed(2)} ${AppStrings.getCurrencySymbol()}',
                    style: TextStyle(color: colorScheme.primary, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ✅ КРУГОВАЯ ДИАГРАММА (TC-25)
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
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse?.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = pieTouchResponse!.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sections: _categoryStats.asMap().entries.map((entry) {
                          final index = entry.key;
                          final stat = entry.value;
                          final isTouched = index == _touchedIndex;
                          return PieChartSectionData(
                            color: Color(stat.colorValue),
                            value: stat.totalAmount,
                            title: '${stat.percentage.toStringAsFixed(0)}%',
                            radius: isTouched ? 70 : 60,
                            titleStyle: TextStyle(
                              fontSize: isTouched ? 14 : 11,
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
                  ..._categoryStats.map((stat) => Padding(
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
                        maxY: _dailyStats.isNotEmpty
                            ? _dailyStats.map((e) => e.totalAmount).reduce((a, b) => a > b ? a : b) * 1.2
                            : 100,
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final stat = _dailyStats[group.x.toInt()];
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
                                if (value.toInt() < _dailyStats.length) {
                                  final date = _dailyStats[value.toInt()].date;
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
                        barGroups: _dailyStats.asMap().entries.map((entry) {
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
      ),
    );
  }
}