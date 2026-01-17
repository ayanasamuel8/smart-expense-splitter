import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/participant.dart';

/// Widget for inputting participant information.
class ParticipantInputCard extends StatelessWidget {
  final Participant participant;
  final VoidCallback onRemove;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<double> onAmountChanged;
  final bool showAmountField;

  const ParticipantInputCard({
    super.key,
    required this.participant,
    required this.onRemove,
    required this.onNameChanged,
    required this.onAmountChanged,
    this.showAmountField = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: participant.name,
                    decoration: const InputDecoration(
                      labelText: 'Participant Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    onChanged: onNameChanged,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name is required';
                      }
                      return null;
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: onRemove,
                  tooltip: 'Remove participant',
                ),
              ],
            ),
            if (showAmountField) ...[
              const SizedBox(height: 16),
              TextFormField(
                initialValue: participant.amount > 0 
                    ? participant.amount.toStringAsFixed(2) 
                    : '',
                decoration: const InputDecoration(
                  labelText: 'Amount to Pay',
                  prefixIcon: Icon(Icons.attach_money),
                  helperText: 'Enter the amount for this participant',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                onChanged: (value) {
                  final amount = double.tryParse(value) ?? 0;
                  onAmountChanged(amount);
                },
                validator: (value) {
                  if (showAmountField) {
                    if (value == null || value.isEmpty) {
                      return 'Amount is required for custom split';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
