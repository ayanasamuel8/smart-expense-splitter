import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/participant.dart';
import '../providers/expense_provider.dart';
import '../widgets/participant_input_card.dart';
import '../widgets/split_type_selector.dart';
import 'summary_page.dart';

/// Page for adding a new expense with participants.
class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  
  SplitType _selectedSplitType = SplitType.equal;
  final List<Participant> _participants = [];
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    // Start with two participants
    _addParticipant();
    _addParticipant();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _addParticipant() {
    setState(() {
      _participants.add(
        Participant(
          id: _uuid.v4(),
          name: '',
          amount: 0,
        ),
      );
    });
  }

  void _removeParticipant(int index) {
    if (_participants.length > 1) {
      setState(() {
        _participants.removeAt(index);
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one participant is required')),
      );
    }
  }

  void _updateParticipantName(int index, String name) {
    setState(() {
      _participants[index] = _participants[index].copyWith(name: name);
    });
  }

  void _updateParticipantAmount(int index, double amount) {
    setState(() {
      _participants[index] = _participants[index].copyWith(amount: amount);
    });
  }

  Future<void> _submitExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final totalAmount = double.tryParse(_amountController.text);
    if (totalAmount == null || totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    // Validate custom split totals
    if (_selectedSplitType == SplitType.custom) {
      final sum = _participants.fold<double>(0, (sum, p) => sum + p.amount);
      const tolerance = 0.01;
      if ((sum - totalAmount).abs() > tolerance) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Custom amounts (\$${sum.toStringAsFixed(2)}) must equal total amount (\$${totalAmount.toStringAsFixed(2)})',
            ),
          ),
        );
        return;
      }
    }

    final expense = Expense(
      id: _uuid.v4(),
      name: _nameController.text.trim(),
      totalAmount: totalAmount,
      participants: _participants,
      splitType: _selectedSplitType,
      createdAt: DateTime.now(),
    );

    final provider = context.read<ExpenseProvider>();
    final success = await provider.addExpense(expense);

    if (!mounted) return;

    if (success) {
      // Navigate to summary page
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SummaryPage(expense: provider.currentExpense!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Failed to add expense'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ExpenseProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Expense Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Expense Name',
                hintText: 'e.g., Dinner at Restaurant',
                prefixIcon: Icon(Icons.receipt_long),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Expense name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Total Amount
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Total Amount',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Amount is required';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Split Type Selector
            SplitTypeSelector(
              selectedType: _selectedSplitType,
              onChanged: (type) {
                setState(() {
                  _selectedSplitType = type;
                });
              },
            ),
            const SizedBox(height: 24),

            // Participants Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Participants',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: _addParticipant,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Participants List
            ..._participants.asMap().entries.map((entry) {
              final index = entry.key;
              final participant = entry.value;
              return ParticipantInputCard(
                key: ValueKey(participant.id),
                participant: participant,
                onRemove: () => _removeParticipant(index),
                onNameChanged: (name) => _updateParticipantName(index, name),
                onAmountChanged: (amount) => _updateParticipantAmount(index, amount),
                showAmountField: _selectedSplitType == SplitType.custom,
              );
            }),

            const SizedBox(height: 32),

            // Submit Button
            ElevatedButton(
              onPressed: isLoading ? null : _submitExpense,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Calculate Split'),
            ),
          ],
        ),
      ),
    );
  }
}
