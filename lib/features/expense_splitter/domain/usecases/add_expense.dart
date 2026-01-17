import 'package:dartz/dartz.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';

/// Use case for adding a new expense to storage.
/// Follows single responsibility principle - only handles adding expenses.
class AddExpense {
  final ExpenseRepository repository;

  AddExpense(this.repository);

  /// Executes the use case
  Future<Either<Failure, Expense>> call(Expense expense) async {
    // Validation
    if (expense.name.trim().isEmpty) {
      return const Left(ValidationFailure('Expense name cannot be empty'));
    }

    if (expense.totalAmount <= 0) {
      return const Left(ValidationFailure('Total amount must be greater than zero'));
    }

    if (expense.participants.isEmpty) {
      return const Left(ValidationFailure('At least one participant is required'));
    }

    // Validate participants
    for (final participant in expense.participants) {
      if (participant.name.trim().isEmpty) {
        return const Left(ValidationFailure('Participant name cannot be empty'));
      }
      if (participant.amount < 0) {
        return const Left(ValidationFailure('Participant amount cannot be negative'));
      }
    }

    return await repository.addExpense(expense);
  }
}
