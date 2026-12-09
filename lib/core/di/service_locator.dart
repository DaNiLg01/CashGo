import 'package:get_it/get_it.dart';
import '../database/app_database.dart';
import '../../features/expenses/data/services/storage_service.dart';
import '../../features/categories/data/category_service.dart';
import '../../features/expenses/domain/repositories/expense_repository.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/categories/domain/repositories/category_repository.dart';
import '../../features/categories/data/repositories/category_repository_impl.dart';
import '../../features/stats/presentation/bloc/stats_cubit.dart';
import '../../features/categories/presentation/bloc/category_cubit.dart';

// Импорты Use Cases
import '../../features/expenses/domain/usecases/get_expenses.dart';
import '../../features/expenses/domain/usecases/add_expense.dart';
import '../../features/expenses/domain/usecases/update_expense.dart';
import '../../features/expenses/domain/usecases/delete_expense.dart';
import '../../features/expenses/domain/usecases/reassign_expenses_category.dart';
import '../../features/expenses/domain/usecases/count_expenses_by_category.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // 1. База данных
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // 2. Сервисы
  getIt.registerLazySingleton<StorageService>(() {
    StorageService.init(getIt<AppDatabase>());
    return StorageService();
  });

  getIt.registerLazySingleton<CategoryService>(() {
    CategoryService.init(getIt<AppDatabase>());
    return CategoryService();
  });

  // 3. Репозитории
  getIt.registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl());
  getIt.registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl());

  // 4. Use Cases
  getIt.registerFactory<GetExpenses>(() => GetExpenses(getIt<ExpenseRepository>()));
  getIt.registerFactory<AddExpense>(() => AddExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<UpdateExpense>(() => UpdateExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<DeleteExpense>(() => DeleteExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<ReassignExpensesCategory>(() => ReassignExpensesCategory(getIt<ExpenseRepository>()));
  getIt.registerFactory<CountExpensesByCategory>(() => CountExpensesByCategory(getIt<ExpenseRepository>()));

  // 5. Cubit'ы
  getIt.registerFactory<CategoryCubit>(() => CategoryCubit(getIt<CategoryRepository>()));
  getIt.registerFactory<StatsCubit>(() => StatsCubit(getIt<ExpenseRepository>(), getIt<CategoryRepository>()));

  // 6. Принудительная инициализация синглтонов
  getIt<AppDatabase>();
  getIt<StorageService>();
  getIt<CategoryService>();
  getIt<ExpenseRepository>();
  getIt<CategoryRepository>();
}