import 'package:equatable/equatable.dart';
import 'participant.dart';

/// Enum representing the type of expense split
enum SplitType {
  equal,
  custom,
}

/// Domain entity representing an expense to be split among participants.
/// Framework-independent and contains core business logic.
class Expense extends Equatable {
  final String id;
  final String name;
  final double totalAmount;
  final List<Participant> participants;
  final SplitType splitType;
  final DateTime createdAt;

  const Expense({
    required this.id,
    required this.name,
    required this.totalAmount,
    required this.participants,
    required this.splitType,
    required this.createdAt,
  });

  /// Creates a copy with updated fields
  Expense copyWith({
    String? id,
    String? name,
    double? totalAmount,
    List<Participant>? participants,
    SplitType? splitType,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      name: name ?? this.name,
      totalAmount: totalAmount ?? this.totalAmount,
      participants: participants ?? this.participants,
      splitType: splitType ?? this.splitType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, totalAmount, participants, splitType, createdAt];

  @override
  String toString() => 'Expense(id: $id, name: $name, totalAmount: $totalAmount, splitType: $splitType)';
}
