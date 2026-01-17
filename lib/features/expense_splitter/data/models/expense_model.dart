import '../../domain/entities/expense.dart';
import 'participant_model.dart';

/// Data model extending Expense entity with JSON serialization.
class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.name,
    required super.totalAmount,
    required super.participants,
    required super.splitType,
    required super.createdAt,
  });

  /// Creates ExpenseModel from Expense entity
  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      name: expense.name,
      totalAmount: expense.totalAmount,
      participants: expense.participants,
      splitType: expense.splitType,
      createdAt: expense.createdAt,
    );
  }

  /// Creates ExpenseModel from JSON
  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      name: json['name'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      participants: (json['participants'] as List)
          .map((p) => ParticipantModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      splitType: SplitType.values.firstWhere(
        (e) => e.name == json['splitType'] as String,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// Converts ExpenseModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'totalAmount': totalAmount,
      'participants': participants
          .map((p) => ParticipantModel.fromEntity(p).toJson())
          .toList(),
      'splitType': splitType.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
