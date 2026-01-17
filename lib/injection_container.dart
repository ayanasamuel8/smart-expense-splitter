import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/expense_splitter/data/datasources/expense_local_datasource.dart';
import 'features/expense_splitter/data/repositories/expense_repository_impl.dart';
import 'features/expense_splitter/domain/repositories/expense_repository.dart';
import 'features/expense_splitter/domain/usecases/add_expense.dart';
import 'features/expense_splitter/domain/usecases/calculate_split.dart';
import 'features/expense_splitter/domain/usecases/get_expense_history.dart';
import 'features/expense_splitter/domain/usecases/delete_expense.dart';
import 'features/expense_splitter/presentation/providers/expense_provider.dart';
import 'core/theme/theme_provider.dart';

/// Service locator for dependency injection.
/// Centralizes all dependency registrations using GetIt.
final sl = GetIt.instance;

/// Initializes all dependencies.
/// Must be called before running the app.
Future<void> init() async {
  //! Features - Expense Splitter
  
  // Providers
  sl.registerFactory(
    () => ExpenseProvider(
      addExpenseUseCase: sl(),
      calculateSplitUseCase: sl(),
      getExpenseHistoryUseCase: sl(),
      deleteExpenseUseCase: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => CalculateSplit());
  sl.registerLazySingleton(() => GetExpenseHistory(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));

  // Repository
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(localDataSource: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<ExpenseLocalDataSource>(
    () => ExpenseLocalDataSourceImpl(sharedPreferences: sl()),
  );

  //! Core
  
  // Theme Provider
  sl.registerLazySingleton(() => ThemeProvider(sl()));

  //! External
  
  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
