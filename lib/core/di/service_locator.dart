import 'package:get_it/get_it.dart';
import '../database/app_database.dart';
import '../../features/expenses/data/services/storage_service.dart';
import '../../features/categories/data/category_service.dart';
import '../../features/expenses/domain/repositories/expense_repository.dart';
import '../../features/expenses/data/repositories/expense_repository_impl.dart';
import '../../features/stats/presentation/bloc/stats_cubit.dart'; // ✅ ДОБАВЬ
// Импорты Use Cases
import '../../features/expenses/domain/usecases/get_expenses.dart';
import '../../features/expenses/domain/usecases/add_expense.dart';
import '../../features/expenses/domain/usecases/update_expense.dart';
import '../../features/expenses/domain/usecases/delete_expense.dart';
import '../../features/expenses/domain/usecases/reassign_expenses_category.dart';
import '../../features/expenses/domain/usecases/count_expenses_by_category.dart';

// Импорт CategoryCubit
import '../../features/categories/presentation/bloc/category_cubit.dart';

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

  // 3. Репозиторий
  getIt.registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl());

  // 4. Use Cases
  getIt.registerFactory<GetExpenses>(() => GetExpenses(getIt<ExpenseRepository>()));
  getIt.registerFactory<AddExpense>(() => AddExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<UpdateExpense>(() => UpdateExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<DeleteExpense>(() => DeleteExpense(getIt<ExpenseRepository>()));
  getIt.registerFactory<ReassignExpensesCategory>(() => ReassignExpensesCategory(getIt<ExpenseRepository>()));
  getIt.registerFactory<CountExpensesByCategory>(() => CountExpensesByCategory(getIt<ExpenseRepository>()));

  // 5. Cubit'ы
  getIt.registerFactory<CategoryCubit>(() => CategoryCubit());
  getIt.registerFactory<StatsCubit>(() => StatsCubit()); // ✅ ДОБАВЬ ЭТУ СТРОКУ

  // 6. Принудительная инициализация синглтонов
  getIt<AppDatabase>();
  getIt<StorageService>();
  getIt<CategoryService>();
  getIt<ExpenseRepository>();
}