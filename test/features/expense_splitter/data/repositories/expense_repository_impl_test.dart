import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:smart_expense_splitter/features/expense_splitter/data/datasources/expense_local_datasource.dart';
import 'package:smart_expense_splitter/features/expense_splitter/data/models/expense_model.dart';
import 'package:smart_expense_splitter/features/expense_splitter/data/models/participant_model.dart';
import 'package:smart_expense_splitter/features/expense_splitter/data/repositories/expense_repository_impl.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/expense.dart';
import 'package:smart_expense_splitter/core/error/failures.dart';

class MockExpenseLocalDataSource extends Mock implements ExpenseLocalDataSource {}

void main() {
  late ExpenseRepositoryImpl repository;
  late MockExpenseLocalDataSource mockLocalDataSource;

  setUp(() {
    mockLocalDataSource = MockExpenseLocalDataSource();
    repository = ExpenseRepositoryImpl(localDataSource: mockLocalDataSource);
  });

  setUpAll(() {
    registerFallbackValue(
      ExpenseModel(
        id: '1',
        name: 'Test',
        totalAmount: 100,
        participants: const [],
        splitType: SplitType.equal,
        createdAt: DateTime(2024, 1, 1),
      ),
    );
  });

  final testExpenseModel = ExpenseModel(
    id: '1',
    name: 'Dinner',
    totalAmount: 100,
    participants: const [
      ParticipantModel(id: '1', name: 'Alice', amount: 50),
      ParticipantModel(id: '2', name: 'Bob', amount: 50),
    ],
    splitType: SplitType.equal,
    createdAt: DateTime(2024, 1, 1),
  );

  group('addExpense', () {
    test('should save expense to local data source', () async {
      // Arrange
      when(() => mockLocalDataSource.saveExpense(any()))
          .thenAnswer((_) async => Future.value());

      // Act
      final result = await repository.addExpense(testExpenseModel);

      // Assert
      expect(result, Right(testExpenseModel));
      verify(() => mockLocalDataSource.saveExpense(any())).called(1);
    });

    test('should return CacheFailure when data source throws CacheException', () async {
      // Arrange
      when(() => mockLocalDataSource.saveExpense(any()))
          .thenThrow(CacheException('Storage error'));

      // Act
      final result = await repository.addExpense(testExpenseModel);

      // Assert
      expect(result, const Left(CacheFailure('Storage error')));
      verify(() => mockLocalDataSource.saveExpense(any())).called(1);
    });

    test('should return UnexpectedFailure when data source throws unexpected error', () async {
      // Arrange
      when(() => mockLocalDataSource.saveExpense(any()))
          .thenThrow(Exception('Unexpected error'));

      // Act
      final result = await repository.addExpense(testExpenseModel);

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<UnexpectedFailure>()),
        (_) => fail('Expected Left but got Right'),
      );
    });
  });

  group('getExpenseHistory', () {
    test('should return list of expenses from local data source', () async {
      // Arrange
      final testExpenses = [testExpenseModel];
      when(() => mockLocalDataSource.getAllExpenses())
          .thenAnswer((_) async => testExpenses);

      // Act
      final result = await repository.getExpenseHistory();

      // Assert
      expect(result, Right(testExpenses));
      verify(() => mockLocalDataSource.getAllExpenses()).called(1);
    });

    test('should return empty list when no expenses', () async {
      // Arrange
      when(() => mockLocalDataSource.getAllExpenses())
          .thenAnswer((_) async => []);

      // Act
      final result = await repository.getExpenseHistory();

      // Assert
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (expenses) => expect(expenses, isEmpty),
      );
    });

    test('should return CacheFailure when data source throws CacheException', () async {
      // Arrange
      when(() => mockLocalDataSource.getAllExpenses())
          .thenThrow(CacheException('Failed to retrieve'));

      // Act
      final result = await repository.getExpenseHistory();

      // Assert
      expect(result, const Left(CacheFailure('Failed to retrieve')));
    });
  });

  group('deleteExpense', () {
    const testExpenseId = '1';

    test('should delete expense from local data source', () async {
      // Arrange
      when(() => mockLocalDataSource.deleteExpense(testExpenseId))
          .thenAnswer((_) async => Future.value());

      // Act
      final result = await repository.deleteExpense(testExpenseId);

      // Assert
      expect(result, const Right(null));
      verify(() => mockLocalDataSource.deleteExpense(testExpenseId)).called(1);
    });

    test('should return CacheFailure when data source throws CacheException', () async {
      // Arrange
      when(() => mockLocalDataSource.deleteExpense(testExpenseId))
          .thenThrow(CacheException('Delete failed'));

      // Act
      final result = await repository.deleteExpense(testExpenseId);

      // Assert
      expect(result, const Left(CacheFailure('Delete failed')));
    });
  });

  group('getExpenseById', () {
    const testExpenseId = '1';

    test('should return expense when found', () async {
      // Arrange
      when(() => mockLocalDataSource.getExpenseById(testExpenseId))
          .thenAnswer((_) async => testExpenseModel);

      // Act
      final result = await repository.getExpenseById(testExpenseId);

      // Assert
      expect(result, Right(testExpenseModel));
    });

    test('should return CacheFailure when expense not found', () async {
      // Arrange
      when(() => mockLocalDataSource.getExpenseById(testExpenseId))
          .thenAnswer((_) async => null);

      // Act
      final result = await repository.getExpenseById(testExpenseId);

      // Assert
      expect(result, const Left(CacheFailure('Expense not found')));
    });
  });
}
