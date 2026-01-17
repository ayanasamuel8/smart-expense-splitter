import 'package:dartz/dartz.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';

/// Use case for retrieving all saved expenses from storage.
class GetExpenseHistory {
  final ExpenseRepository repository;

  GetExpenseHistory(this.repository);

  /// Executes the use case
  Future<Either<Failure, List<Expense>>> call() async {
    return await repository.getExpenseHistory();
  }
}
