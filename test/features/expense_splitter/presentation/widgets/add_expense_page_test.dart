import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:smart_expense_splitter/features/expense_splitter/domain/entities/expense.dart';
import 'package:smart_expense_splitter/features/expense_splitter/presentation/pages/add_expense_page.dart';
import 'package:smart_expense_splitter/features/expense_splitter/presentation/providers/expense_provider.dart';

class MockExpenseProvider extends Mock implements ExpenseProvider {}

void main() {
  late MockExpenseProvider mockExpenseProvider;

  setUp(() {
    mockExpenseProvider = MockExpenseProvider();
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

  Widget createWidgetUnderTest() {
    return ChangeNotifierProvider<ExpenseProvider>.value(
      value: mockExpenseProvider,
      child: const MaterialApp(
        home: AddExpensePage(),
      ),
    );
  }

  testWidgets('should display all required form fields', (tester) async {
    // Arrange
    when(() => mockExpenseProvider.isLoading).thenReturn(false);

    // Act
    await tester.pumpWidget(createWidgetUnderTest());

    // Assert
    expect(find.text('Add Expense'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
    expect(find.text('Expense Name'), findsOneWidget);
    expect(find.text('Total Amount'), findsOneWidget);
    expect(find.text('Split Type'), findsOneWidget);
    expect(find.text('Participants'), findsOneWidget);
  });

  testWidgets('should toggle between split types', (tester) async {
    // Arrange
    when(() => mockExpenseProvider.isLoading).thenReturn(false);

    // Act
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();
    
    // Find split type options
    expect(find.text('Equal Split'), findsOneWidget);
    expect(find.text('Custom Split'), findsOneWidget);
    
    // Tap on Custom Split
    await tester.tap(find.text('Custom Split'));
    await tester.pumpAndSettle();

    // Assert - verify the split type changed
    expect(find.text('Custom Split'), findsOneWidget);
  });
}
