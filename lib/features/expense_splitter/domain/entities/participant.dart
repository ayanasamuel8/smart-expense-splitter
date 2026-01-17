import 'package:equatable/equatable.dart';

/// Domain entity representing a participant in an expense split.
/// Framework-independent and contains core business logic.
class Participant extends Equatable {
  final String id;
  final String name;
  final double amount;
  final bool isPaid;

  const Participant({
    required this.id,
    required this.name,
    required this.amount,
    this.isPaid = false,
  });

  /// Creates a copy with updated fields
  Participant copyWith({
    String? id,
    String? name,
    double? amount,
    bool? isPaid,
  }) {
    return Participant(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  @override
  List<Object?> get props => [id, name, amount, isPaid];

  @override
  String toString() => 'Participant(id: $id, name: $name, amount: $amount, isPaid: $isPaid)';
}
