import 'package:flutter/material.dart';
import '../../domain/entities/expense.dart';

/// Widget for selecting split type (equal or custom).
class SplitTypeSelector extends StatelessWidget {
  final SplitType selectedType;
  final ValueChanged<SplitType> onChanged;

  const SplitTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Split Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildSplitOption(
              context: context,
              type: SplitType.equal,
              icon: Icons.balance,
              title: 'Equal Split',
              subtitle: 'Divide amount equally among all participants',
            ),
            const SizedBox(height: 8),
            _buildSplitOption(
              context: context,
              type: SplitType.custom,
              icon: Icons.tune,
              title: 'Custom Split',
              subtitle: 'Manually specify amount for each participant',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitOption({
    required BuildContext context,
    required SplitType type,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isSelected = selectedType == type;
    
    return InkWell(
      onTap: () => onChanged(type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}
