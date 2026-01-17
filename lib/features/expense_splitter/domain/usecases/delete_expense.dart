import 'package:dartz/dartz.dart';
import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';

/// Use case for deleting an expense from storage.
class DeleteExpense {
  final ExpenseRepository repository;

  DeleteExpense(this.repository);

  /// Executes the use case
  Future<Either<Failure, void>> call(String expenseId) async {
    if (expenseId.trim().isEmpty) {
      return const Left(ValidationFailure('Expense ID cannot be empty'));
    }

    return await repository.deleteExpense(expenseId);
  }
}
