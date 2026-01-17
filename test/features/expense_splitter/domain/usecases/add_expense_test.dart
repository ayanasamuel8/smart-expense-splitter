import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/participant.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/repositories/expense_repository.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/add_expense.dart';
import 'package:smart_expense_splitter/core/error/failures.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late AddExpense useCase;
  late MockExpenseRepository mockRepository;

  setUp(() {
    mockRepository = MockExpenseRepository();
    useCase = AddExpense(mockRepository);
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
  });

  final testExpense = Expense(
    id: '1',
    name: 'Dinner',
    totalAmount: 100,
    participants: [
      const Participant(id: '1', name: 'Alice', amount: 50),
      const Participant(id: '2', name: 'Bob', amount: 50),
    ],
    splitType: SplitType.equal,
    createdAt: DateTime(2024, 1, 1),
  );

  test('should add expense successfully', () async {
    // Arrange
    when(() => mockRepository.addExpense(any()))
        .thenAnswer((_) async => Right(testExpense));

    // Act
    final result = await useCase(testExpense);

    // Assert
    expect(result, Right(testExpense));
    verify(() => mockRepository.addExpense(testExpense)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return ValidationFailure when expense name is empty', () async {
    // Arrange
    final invalidExpense = testExpense.copyWith(name: '  ');

    // Act
    final result = await useCase(invalidExpense);

    // Assert
    expect(result, const Left(ValidationFailure('Expense name cannot be empty')));
    verifyNever(() => mockRepository.addExpense(any()));
  });

  test('should return ValidationFailure when total amount is zero or negative', () async {
    // Arrange
    final invalidExpense = testExpense.copyWith(totalAmount: 0);

    // Act
    final result = await useCase(invalidExpense);

    // Assert
    expect(result, const Left(ValidationFailure('Total amount must be greater than zero')));
    verifyNever(() => mockRepository.addExpense(any()));
  });

  test('should return ValidationFailure when no participants', () async {
    // Arrange
    final invalidExpense = testExpense.copyWith(participants: []);

    // Act
    final result = await useCase(invalidExpense);

    // Assert
    expect(result, const Left(ValidationFailure('At least one participant is required')));
    verifyNever(() => mockRepository.addExpense(any()));
  });

  test('should return ValidationFailure when participant name is empty', () async {
    // Arrange
    final invalidExpense = testExpense.copyWith(
      participants: [
        const Participant(id: '1', name: '', amount: 50),
      ],
    );

    // Act
    final result = await useCase(invalidExpense);

    // Assert
    expect(result, const Left(ValidationFailure('Participant name cannot be empty')));
    verifyNever(() => mockRepository.addExpense(any()));
  });

  test('should return CacheFailure when repository fails', () async {
    // Arrange
    when(() => mockRepository.addExpense(any()))
        .thenAnswer((_) async => const Left(CacheFailure('Storage error')));

    // Act
    final result = await useCase(testExpense);

    // Assert
    expect(result, const Left(CacheFailure('Storage error')));
    verify(() => mockRepository.addExpense(testExpense)).called(1);
  });
}
