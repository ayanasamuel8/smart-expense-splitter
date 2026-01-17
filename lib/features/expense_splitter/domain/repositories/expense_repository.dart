import 'package:dartz/dartz.dart';
import '../entities/expense.dart';
import '../../../../core/error/failures.dart';

/// Abstract repository interface defining expense-related operations.
/// This interface is framework-independent and is implemented by the data layer.
abstract class ExpenseRepository {
  /// Adds a new expense to storage
  Future<Either<Failure, Expense>> addExpense(Expense expense);

  /// Retrieves all saved expenses from storage
  Future<Either<Failure, List<Expense>>> getExpenseHistory();

  /// Deletes an expense from storage by ID
  Future<Either<Failure, void>> deleteExpense(String expenseId);

  /// Retrieves a specific expense by ID
  Future<Either<Failure, Expense>> getExpenseById(String expenseId);
}
