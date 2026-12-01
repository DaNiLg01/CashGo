import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../data/category.dart';
import 'bloc/category_cubit.dart';
import 'bloc/categories_state.dart';
import 'category_form_dialog.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoryCubit>()..loadCategories(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = colorScheme.surface;
    final textColor = colorScheme.onSurface;
    final subtitleColor = colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.surfaceLight,
        title: Text(
          AppStrings.tr('categoriesScreen'),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textLight : Colors.black87,
          ),
        ),
        iconTheme: IconThemeData(color: isDark ? AppColors.textLight : Colors.black87),
        elevation: isDark ? 0 : 1,
      ),
      body: BlocConsumer<CategoryCubit, CategoriesState>(
        listener: (context, state) {
          if (state is CategoriesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
        builder: (context, state) {
          // Состояние загрузки
          if (state is CategoriesInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          // Состояние ошибки без категорий
          if (state is CategoriesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, style: TextStyle(color: textColor)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<CategoryCubit>().loadCategories(),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          // Достаём список категорий из любого "успешного" состояния
          final List<Category> categories;
          if (state is CategoriesLoaded) {
            categories = state.categories;
          } else if (state is CategorySaved) {
            categories = state.categories;
          } else if (state is CategoryDeleted) {
            categories = state.categories;
          } else {
            categories = [];
          }

          // Пустой список
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category, size: 64, color: subtitleColor),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.tr('noCategories'),
                    style: TextStyle(color: subtitleColor, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // Список категорий
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                color: surfaceColor,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: category.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.iconData, color: category.color, size: 24),
                  ),
                  title: Text(
                    AppStrings.translateCategory(category.name),
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: subtitleColor),
                        onPressed: () => _showCategoryForm(context, category: category),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red.withOpacity(0.7)),
                        onPressed: () => _confirmAndDelete(context, category),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryForm(context),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }

  // Диалог создания/редактирования категории
  Future<void> _showCategoryForm(BuildContext context, {Category? category}) async {
    final result = await showDialog<Category>(
      context: context,
      builder: (context) => CategoryFormDialog(category: category),
    );

    if (result != null && context.mounted) {
      if (category == null) {
        context.read<CategoryCubit>().addCategory(result);
      } else {
        context.read<CategoryCubit>().updateCategory(result);
      }
    }
  }

  // Диалог подтверждения удаления (с проверкой расходов)
  Future<void> _confirmAndDelete(BuildContext context, Category category) async {
    final cubit = context.read<CategoryCubit>();

    // Получаем count через Cubit, а не напрямую из репозитория
    final count = await cubit.getExpensesCount(category.id);

    if (!context.mounted) return;

    bool confirmDelete = false;

    if (count > 0) {
      confirmDelete = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.tr('cannotDeleteCategory')),
          content: Text(
            AppStrings.tr('categoryUsedInExpenses', params: {
              'name': AppStrings.translateCategory(category.name),
              'count': count.toString(),
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.tr('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: Text(AppStrings.tr('deleteAnyway')),
            ),
          ],
        ),
      ) ?? false;
    } else {
      confirmDelete = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.tr('delete')),
          content: Text(
            AppStrings.tr('deleteCategoryConfirm', params: {
              'name': AppStrings.translateCategory(category.name),
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.tr('cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.tr('delete')),
            ),
          ],
        ),
      ) ?? false;
    }

    if (confirmDelete) {
      await cubit.deleteCategory(category.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.tr('categoryDeleted')),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}