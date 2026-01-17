import 'package:flutter/foundation.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/participant.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/calculate_split.dart';
import '../../domain/usecases/get_expense_history.dart';
import '../../domain/usecases/delete_expense.dart';

/// State enum for expense operations
enum ExpenseState {
  initial,
  loading,
  loaded,
  error,
}

/// Provider for managing expense state and operations.
/// Uses ChangeNotifier for state management.
class ExpenseProvider extends ChangeNotifier {
  final AddExpense addExpenseUseCase;
  final CalculateSplit calculateSplitUseCase;
  final GetExpenseHistory getExpenseHistoryUseCase;
  final DeleteExpense deleteExpenseUseCase;

  ExpenseProvider({
    required this.addExpenseUseCase,
    required this.calculateSplitUseCase,
    required this.getExpenseHistoryUseCase,
    required this.deleteExpenseUseCase,
  });

  // State management
  ExpenseState _state = ExpenseState.initial;
  List<Expense> _expenses = [];
  String? _errorMessage;
  Expense? _currentExpense;

  // Getters
  ExpenseState get state => _state;
  List<Expense> get expenses => _expenses;
  String? get errorMessage => _errorMessage;
  Expense? get currentExpense => _currentExpense;
  bool get isLoading => _state == ExpenseState.loading;

  /// Loads all expense history
  Future<void> loadExpenseHistory() async {
    _setState(ExpenseState.loading);

    final result = await getExpenseHistoryUseCase();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(ExpenseState.error);
      },
      (expenses) {
        _expenses = expenses;
        _errorMessage = null;
        _setState(ExpenseState.loaded);
      },
    );
  }

  /// Adds a new expense
  Future<bool> addExpense(Expense expense) async {
    _setState(ExpenseState.loading);

    // Calculate split before adding
    final calculatedResult = calculateSplitUseCase(
      participants: expense.participants,
      totalAmount: expense.totalAmount,
      splitType: expense.splitType,
    );

    // Handle calculation result
    final calculatedParticipants = calculatedResult.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(ExpenseState.error);
        return null;
      },
      (participants) => participants,
    );

    if (calculatedParticipants == null) {
      return false;
    }

    // Update expense with calculated participants
    final updatedExpense = expense.copyWith(participants: calculatedParticipants);

    // Add to repository
    final result = await addExpenseUseCase(updatedExpense);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(ExpenseState.error);
        return false;
      },
      (addedExpense) {
        _currentExpense = addedExpense;
        _errorMessage = null;
        // Reload history to include new expense
        loadExpenseHistory();
        return true;
      },
    );
  }

  /// Deletes an expense by ID
  Future<bool> deleteExpense(String expenseId) async {
    _setState(ExpenseState.loading);

    final result = await deleteExpenseUseCase(expenseId);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _setState(ExpenseState.error);
        return false;
      },
      (_) {
        _errorMessage = null;
        // Reload history after deletion
        loadExpenseHistory();
        return true;
      },
    );
  }

  /// Calculates split for participants
  List<Participant>? calculateSplit({
    required List<Participant> participants,
    required double totalAmount,
    required SplitType splitType,
  }) {
    final result = calculateSplitUseCase(
      participants: participants,
      totalAmount: totalAmount,
      splitType: splitType,
    );

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        return null;
      },
      (calculatedParticipants) {
        _errorMessage = null;
        return calculatedParticipants;
      },
    );
  }

  /// Sets the current expense for viewing
  void setCurrentExpense(Expense? expense) {
    _currentExpense = expense;
    notifyListeners();
  }

  /// Clears error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Helper method to set state and notify listeners
  void _setState(ExpenseState newState) {
    _state = newState;
    notifyListeners();
  }
}
