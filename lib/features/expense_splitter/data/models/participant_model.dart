import '../../domain/entities/participant.dart';

/// Data model extending Participant entity with JSON serialization.
class ParticipantModel extends Participant {
  const ParticipantModel({
    required super.id,
    required super.name,
    required super.amount,
    super.isPaid,
  });

  /// Creates ParticipantModel from Participant entity
  factory ParticipantModel.fromEntity(Participant participant) {
    return ParticipantModel(
      id: participant.id,
      name: participant.name,
      amount: participant.amount,
      isPaid: participant.isPaid,
    );
  }

  /// Creates ParticipantModel from JSON
  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }

  /// Converts ParticipantModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'isPaid': isPaid,
    };
  }
}
