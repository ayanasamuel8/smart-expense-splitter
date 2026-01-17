import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/participant.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/usecases/calculate_split.dart';
import 'package:smart_expense_splitter/core/error/failures.dart';

void main() {
  late CalculateSplit useCase;

  setUp(() {
    useCase = CalculateSplit();
  });

  group('Equal Split', () {
    test('should calculate equal split correctly', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 0),
        const Participant(id: '2', name: 'Bob', amount: 0),
        const Participant(id: '3', name: 'Charlie', amount: 0),
      ];
      const totalAmount = 150.0;

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: totalAmount,
        splitType: SplitType.equal,
      );

      // Assert
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (calculatedParticipants) {
          expect(calculatedParticipants.length, 3);
          for (final participant in calculatedParticipants) {
            expect(participant.amount, 50.0);
          }
        },
      );
    });

    test('should handle uneven split correctly', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 0),
        const Participant(id: '2', name: 'Bob', amount: 0),
      ];
      const totalAmount = 100.33;

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: totalAmount,
        splitType: SplitType.equal,
      );

      // Assert
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (calculatedParticipants) {
          expect(calculatedParticipants.length, 2);
          expect(calculatedParticipants[0].amount, closeTo(50.165, 0.001));
          expect(calculatedParticipants[1].amount, closeTo(50.165, 0.001));
        },
      );
    });
  });

  group('Custom Split', () {
    test('should validate custom split correctly when amounts match total', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 60),
        const Participant(id: '2', name: 'Bob', amount: 40),
      ];
      const totalAmount = 100.0;

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: totalAmount,
        splitType: SplitType.custom,
      );

      // Assert
      result.fold(
        (failure) => fail('Expected Right but got Left'),
        (calculatedParticipants) {
          expect(calculatedParticipants.length, 2);
          expect(calculatedParticipants[0].amount, 60);
          expect(calculatedParticipants[1].amount, 40);
        },
      );
    });

    test('should return ValidationFailure when custom amounts do not match total', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 60),
        const Participant(id: '2', name: 'Bob', amount: 50),
      ];
      const totalAmount = 100.0;

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: totalAmount,
        splitType: SplitType.custom,
      );

      // Assert
      result.fold(
        (failure) {
          expect(failure, isA<ValidationFailure>());
          expect(failure.message, contains('must equal total amount'));
        },
        (_) => fail('Expected Left but got Right'),
      );
    });

    test('should allow small floating point differences', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 33.33),
        const Participant(id: '2', name: 'Bob', amount: 33.33),
        const Participant(id: '3', name: 'Charlie', amount: 33.34),
      ];
      const totalAmount = 100.0;

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: totalAmount,
        splitType: SplitType.custom,
      );

      // Assert
      result.fold(
        (failure) => fail('Expected Right but got Left: ${failure.message}'),
        (calculatedParticipants) {
          expect(calculatedParticipants.length, 3);
        },
      );
    });
  });

  group('Validation', () {
    test('should return ValidationFailure when no participants', () {
      // Act
      final result = useCase(
        participants: [],
        totalAmount: 100,
        splitType: SplitType.equal,
      );

      // Assert
      result.fold(
        (failure) {
          expect(failure, const ValidationFailure('At least one participant is required'));
        },
        (_) => fail('Expected Left but got Right'),
      );
    });

    test('should return ValidationFailure when total amount is zero', () {
      // Arrange
      final participants = [
        const Participant(id: '1', name: 'Alice', amount: 0),
      ];

      // Act
      final result = useCase(
        participants: participants,
        totalAmount: 0,
        splitType: SplitType.equal,
      );

      // Assert
      result.fold(
        (failure) {
          expect(failure, const ValidationFailure('Total amount must be greater than zero'));
        },
        (_) => fail('Expected Left but got Right'),
      );
    });
  });
}
