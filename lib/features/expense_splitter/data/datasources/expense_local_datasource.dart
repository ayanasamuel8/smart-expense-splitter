import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';

/// Local data source for expense storage using SharedPreferences.
/// Handles CRUD operations for expense persistence.
abstract class ExpenseLocalDataSource {
  /// Saves an expense to local storage
  Future<void> saveExpense(ExpenseModel expense);

  /// Retrieves all expenses from local storage
  Future<List<ExpenseModel>> getAllExpenses();

  /// Deletes an expense from local storage by ID
  Future<void> deleteExpense(String expenseId);

  /// Retrieves a specific expense by ID
  Future<ExpenseModel?> getExpenseById(String expenseId);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _expensesKey = 'CACHED_EXPENSES';

  ExpenseLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> saveExpense(ExpenseModel expense) async {
    try {
      final expenses = await getAllExpenses();
      
      // Remove existing expense with same ID if it exists
      expenses.removeWhere((e) => e.id == expense.id);
      
      // Add new expense
      expenses.add(expense);

      // Convert to JSON and save
      final jsonList = expenses.map((e) => e.toJson()).toList();
      final jsonString = json.encode(jsonList);
      
      await sharedPreferences.setString(_expensesKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to save expense: ${e.toString()}');
    }
  }

  @override
  Future<List<ExpenseModel>> getAllExpenses() async {
    try {
      final jsonString = sharedPreferences.getString(_expensesKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final jsonList = json.decode(jsonString) as List;
      final expenses = jsonList
          .map((jsonItem) => ExpenseModel.fromJson(jsonItem as Map<String, dynamic>))
          .toList();

      // Sort by creation date, newest first
      expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return expenses;
    } catch (e) {
      throw CacheException('Failed to retrieve expenses: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    try {
      final expenses = await getAllExpenses();
      expenses.removeWhere((e) => e.id == expenseId);

      final jsonList = expenses.map((e) => e.toJson()).toList();
      final jsonString = json.encode(jsonList);
      
      await sharedPreferences.setString(_expensesKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to delete expense: ${e.toString()}');
    }
  }

  @override
  Future<ExpenseModel?> getExpenseById(String expenseId) async {
    try {
      final expenses = await getAllExpenses();
      return expenses.cast<ExpenseModel?>().firstWhere(
        (e) => e?.id == expenseId,
        orElse: () => null,
      );
    } catch (e) {
      throw CacheException('Failed to retrieve expense: ${e.toString()}');
    }
  }
}

/// Exception thrown when cache operations fail
class CacheException implements Exception {
  final String message;
  CacheException(this.message);

  @override
  String toString() => message;
}
