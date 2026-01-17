import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/participant.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/add_expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/calculate_split.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/get_expense_history.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/delete_expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/presentation/providers/expense_provider.dart';
import 'package:smart_expense_splitter/core/error/failures.dart';

class MockAddExpense extends Mock implements AddExpense {}
class MockCalculateSplit extends Mock implements CalculateSplit {}
class MockGetExpenseHistory extends Mock implements GetExpenseHistory {}
class MockDeleteExpense extends Mock implements DeleteExpense {}

void main() {
  late ExpenseProvider provider;
  late MockAddExpense mockAddExpense;
  late MockCalculateSplit mockCalculateSplit;
  late MockGetExpenseHistory mockGetExpenseHistory;
  late MockDeleteExpense mockDeleteExpense;

  setUp(() {
    mockAddExpense = MockAddExpense();
    mockCalculateSplit = MockCalculateSplit();
    mockGetExpenseHistory = MockGetExpenseHistory();
    mockDeleteExpense = MockDeleteExpense();
    
    provider = ExpenseProvider(
      addExpenseUseCase: mockAddExpense,
      calculateSplitUseCase: mockCalculateSplit,
      getExpenseHistoryUseCase: mockGetExpenseHistory,
      deleteExpenseUseCase: mockDeleteExpense,
    );
  });

  setUpAll(() {
    registerFallbackValue(
      Expense(
        id: '1',
        name: 'Test',
        totalAmount: 100,
        participants: const [],
        splitType: SplitType.equal,
        createdAt: DateTime(2024, 1, 1),
      ),
    );
    registerFallbackValue(SplitType.equal);
  });

  final testParticipants = [
    const Participant(id: '1', name: 'Alice', amount: 0),
    const Participant(id: '2', name: 'Bob', amount: 0),
  ];

  final testCalculatedParticipants = [
    const Participant(id: '1', name: 'Alice', amount: 50),
    const Participant(id: '2', name: 'Bob', amount: 50),
  ];

  final testExpense = Expense(
    id: '1',
    name: 'Dinner',
    totalAmount: 100,
    participants: testParticipants,
    splitType: SplitType.equal,
    createdAt: DateTime(2024, 1, 1),
  );

  group('loadExpenseHistory', () {
    test('should emit loading then loaded state when successful', () async {
      // Arrange
      final expenses = [testExpense];
      when(() => mockGetExpenseHistory())
          .thenAnswer((_) async => Right(expenses));

      // Act & Assert
      expect(provider.state, ExpenseState.initial);
      
      final future = provider.loadExpenseHistory();
      expect(provider.state, ExpenseState.loading);
      
      await future;
      expect(provider.state, ExpenseState.loaded);
      expect(provider.expenses, expenses);
      expect(provider.errorMessage, null);
    });

    test('should emit loading then error state when failed', () async {
      // Arrange
      when(() => mockGetExpenseHistory())
          .thenAnswer((_) async => const Left(CacheFailure('Error')));

      // Act
      await provider.loadExpenseHistory();

      // Assert
      expect(provider.state, ExpenseState.error);
      expect(provider.errorMessage, 'Error');
    });
  });

  group('addExpense', () {
    test('should calculate split and add expense successfully', () async {
      // Arrange
      when(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).thenReturn(Right(testCalculatedParticipants));

      when(() => mockAddExpense(any()))
          .thenAnswer((_) async => Right(testExpense));

      when(() => mockGetExpenseHistory())
          .thenAnswer((_) async => Right([testExpense]));

      // Act
      final result = await provider.addExpense(testExpense);

      // Assert
      expect(result, true);
      expect(provider.currentExpense, testExpense);
      expect(provider.errorMessage, null);
      verify(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).called(1);
      verify(() => mockAddExpense(any())).called(1);
    });

    test('should return false when calculation fails', () async {
      // Arrange
      when(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).thenReturn(const Left(ValidationFailure('Calculation error')));

      // Act
      final result = await provider.addExpense(testExpense);

      // Assert
      expect(result, false);
      expect(provider.state, ExpenseState.error);
      expect(provider.errorMessage, 'Calculation error');
      verifyNever(() => mockAddExpense(any()));
    });

    test('should return false when adding expense fails', () async {
      // Arrange
      when(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).thenReturn(Right(testCalculatedParticipants));

      when(() => mockAddExpense(any()))
          .thenAnswer((_) async => const Left(CacheFailure('Add failed')));

      // Act
      final result = await provider.addExpense(testExpense);

      // Assert
      expect(result, false);
      expect(provider.state, ExpenseState.error);
      expect(provider.errorMessage, 'Add failed');
    });
  });

  group('deleteExpense', () {
    test('should delete expense and reload history', () async {
      // Arrange
      when(() => mockDeleteExpense('1'))
          .thenAnswer((_) async => const Right(null));
      when(() => mockGetExpenseHistory())
          .thenAnswer((_) async => const Right([]));

      // Act
      final result = await provider.deleteExpense('1');

      // Assert
      expect(result, true);
      expect(provider.errorMessage, null);
      verify(() => mockDeleteExpense('1')).called(1);
      verify(() => mockGetExpenseHistory()).called(1);
    });

    test('should return false when delete fails', () async {
      // Arrange
      when(() => mockDeleteExpense('1'))
          .thenAnswer((_) async => const Left(CacheFailure('Delete failed')));

      // Act
      final result = await provider.deleteExpense('1');

      // Assert
      expect(result, false);
      expect(provider.state, ExpenseState.error);
      expect(provider.errorMessage, 'Delete failed');
    });
  });

  group('calculateSplit', () {
    test('should calculate split successfully', () {
      // Arrange
      when(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).thenReturn(Right(testCalculatedParticipants));

      // Act
      final result = provider.calculateSplit(
        participants: testParticipants,
        totalAmount: 100,
        splitType: SplitType.equal,
      );

      // Assert
      expect(result, testCalculatedParticipants);
      expect(provider.errorMessage, null);
    });

    test('should return null when calculation fails', () {
      // Arrange
      when(() => mockCalculateSplit(
        participants: any(named: 'participants'),
        totalAmount: any(named: 'totalAmount'),
        splitType: any(named: 'splitType'),
      )).thenReturn(const Left(ValidationFailure('Error')));

      // Act
      final result = provider.calculateSplit(
        participants: testParticipants,
        totalAmount: 100,
        splitType: SplitType.equal,
      );

      // Assert
      expect(result, null);
      expect(provider.errorMessage, 'Error');
    });
  });

  test('setCurrentExpense should update current expense', () {
    // Act
    provider.setCurrentExpense(testExpense);

    // Assert
    expect(provider.currentExpense, testExpense);
  });

  test('clearError should clear error message', () {
    // Arrange
    when(() => mockGetExpenseHistory())
        .thenAnswer((_) async => const Left(CacheFailure('Error')));

    // Set an error first
    provider.loadExpenseHistory();

    // Act
    provider.clearError();

    // Assert
    expect(provider.errorMessage, null);
  });
}
