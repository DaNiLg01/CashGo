import 'package:flutter/material.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/service_locator.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../data/models/filter_criteria.dart';
import '../../../categories/data/category.dart';
import '../../../categories/data/category_service.dart';
import '../widgets/expense_item.dart';
import 'add_expense_screen.dart';
import '../../../filters/presentation/filters_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  List<Category> _categories = [];
  FilterCriteria _filterCriteria = const FilterCriteria();
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final expenses = await getIt<ExpenseRepository>().getExpenses();
      final categories = await CategoryService.loadCategories();
      setState(() {
        _expenses = expenses;
        _categories = categories;
      });
    } catch (e) {
      debugPrint('Ошибка загрузки: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters(FilterCriteria criteria) {
    setState(() => _filterCriteria = criteria);
  }

  List<Expense> get _filteredExpenses {
    return _expenses.where((e) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final cat = _categories.firstWhere(
              (c) => c.id == e.categoryId.toString(),
          orElse: () => Category(id: '0', name: 'Неизвестно', iconCode: 'more_horiz', colorValue: 0xFF9E9E9E),
        );
        if (!e.title.toLowerCase().contains(query) &&
            !e.description.toLowerCase().contains(query) &&
            !AppStrings.translateCategory(cat.name).toLowerCase().contains(query) &&
            !e.amount.toString().contains(query)) {
          return false;
        }
      }
      if (_filterCriteria.startDate != null && e.date.isBefore(_filterCriteria.startDate!)) return false;
      if (_filterCriteria.endDate != null && e.date.isAfter(_filterCriteria.endDate!.add(const Duration(days: 1)))) return false;
      if (_filterCriteria.categoryIds.isNotEmpty && !_filterCriteria.categoryIds.contains(e.categoryId)) return false;
      if (_filterCriteria.minAmount != null && e.amount < _filterCriteria.minAmount!) return false;
      if (_filterCriteria.maxAmount != null && e.amount > _filterCriteria.maxAmount!) return false;
      return true;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  // ✅ TC-24: заголовок для группы по дате
  String _getDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return AppStrings.tr('today');
    if (target == yesterday) return AppStrings.tr('yesterday');
    return DateFormat('dd.MM.yyyy').format(target);
  }

  // ✅ TC-03: надёжное удаление
  Future<void> _openExpense(Expense expense) async {
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(builder: (context) => AddExpenseScreen(expense: expense)),
    );

    if (result == null) return;

    if (result is String && result == 'DELETE') {
      // ✅ Явно удаляем и ждём завершения
      await getIt<ExpenseRepository>().deleteExpense(expense.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.tr('expenseDeleted')), backgroundColor: Colors.green),
        );
      }
    } else if (result is Expense) {
      await getIt<ExpenseRepository>().updateExpense(result);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ✅ Группировка по датам (TC-24)
    final filtered = _filteredExpenses;
    final grouped = <String, List<Expense>>{};
    for (final e in filtered) {
      grouped.putIfAbsent(_getDateHeader(e.date), () => []).add(e);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.surfaceLight,
        title: Text(
          AppStrings.tr('homeScreen'),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? AppColors.textLight : Colors.black87),
        ),
        iconTheme: IconThemeData(color: isDark ? AppColors.textLight : Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final result = await showDialog<FilterCriteria>(
                context: context,
                builder: (context) => FiltersScreen(currentCriteria: _filterCriteria),
              );
              if (result != null) _applyFilters(result);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: AppStrings.tr('search'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: colorScheme.surface,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text(AppStrings.tr('noExpenses'), style: TextStyle(color: colorScheme.onSurfaceVariant)))
                : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final group in grouped.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      group.key,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...group.value.map((expense) {
                    final category = _categories.firstWhere(
                          (c) => c.id == expense.categoryId.toString(),
                      orElse: () => Category(id: '0', name: 'Неизвестно', iconCode: 'more_horiz', colorValue: 0xFF9E9E9E),
                    );
                    return GestureDetector(
                      onTap: () => _openExpense(expense),
                      child: ExpenseItem(expense: expense, category: category),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<Object?>(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );
          if (result is Expense) {
            await getIt<ExpenseRepository>().addExpense(result);
            _loadData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}