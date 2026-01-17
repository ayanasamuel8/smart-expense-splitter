import 'package:dartz/dartz.dart';
import '../entities/expense.dart';
import '../entities/participant.dart';
import '../../../../core/error/failures.dart';

/// Use case for calculating how to split an expense among participants.
/// Handles both equal and custom split calculations.
class CalculateSplit {
  /// Calculates the split amounts for participants
  Either<Failure, List<Participant>> call({
    required List<Participant> participants,
    required double totalAmount,
    required SplitType splitType,
  }) {
    if (participants.isEmpty) {
      return const Left(ValidationFailure('At least one participant is required'));
    }

    if (totalAmount <= 0) {
      return const Left(ValidationFailure('Total amount must be greater than zero'));
    }

    switch (splitType) {
      case SplitType.equal:
        return _calculateEqualSplit(participants, totalAmount);
      case SplitType.custom:
        return _validateCustomSplit(participants, totalAmount);
    }
  }

  /// Calculates equal split among all participants
  Either<Failure, List<Participant>> _calculateEqualSplit(
    List<Participant> participants,
    double totalAmount,
  ) {
    final amountPerPerson = totalAmount / participants.length;
    
    final updatedParticipants = participants.map((participant) {
      return participant.copyWith(amount: amountPerPerson);
    }).toList();

    return Right(updatedParticipants);
  }

  /// Validates custom split amounts
  Either<Failure, List<Participant>> _validateCustomSplit(
    List<Participant> participants,
    double totalAmount,
  ) {
    // Ensure all participants have amounts
    for (final participant in participants) {
      if (participant.amount < 0) {
        return const Left(ValidationFailure('Participant amounts cannot be negative'));
      }
    }

    // Calculate total of custom amounts
    final sum = participants.fold<double>(
      0,
      (sum, participant) => sum + participant.amount,
    );

    // Validate that custom amounts equal total
    const tolerance = 0.01; // Allow small floating point differences
    if ((sum - totalAmount).abs() > tolerance) {
      return Left(
        ValidationFailure(
          'Custom amounts (\$${sum.toStringAsFixed(2)}) must equal total amount (\$${totalAmount.toStringAsFixed(2)})',
        ),
      );
    }

    return Right(participants);
  }
}
