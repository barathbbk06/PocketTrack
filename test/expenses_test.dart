import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pockettrack/app/pockettrack_app.dart';
import 'package:pockettrack/core/database/app_database.dart';
import 'package:pockettrack/core/database/models/account_model.dart';
import 'package:pockettrack/core/database/models/category_model.dart';
import 'package:pockettrack/core/database/models/transaction_model.dart';
import 'package:pockettrack/core/database/repositories/account_repository.dart';
import 'package:pockettrack/core/database/repositories/category_repository.dart';
import 'package:pockettrack/core/database/repositories/transaction_repository.dart';

void main() {
  test('Expense CRUD updates account balance accurately', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final accountRepo = DriftAccountRepository(db);
    final categoryRepo = DriftCategoryRepository(db);
    final txRepo = DriftTransactionRepository(db);

    final cashId = await accountRepo.create(
      const AccountModel(
        name: 'Cash',
        type: AccountType.cash,
        initialBalancePaise: 500000, // ₹5,000
      ),
    );
    final foodId = await categoryRepo.create(
      const CategoryModel(
        name: 'Food',
        type: CategoryType.expense,
        isDefault: true,
      ),
    );

    expect(await accountRepo.getBalancePaise(cashId), 500000);

    final txId = await txRepo.create(
      TransactionModel(
        type: TransactionType.expense,
        amountPaise: 120000, // ₹1,200
        accountId: cashId,
        categoryId: foodId,
        title: 'Food',
        transactionDate: DateTime(2026, 12, 21),
      ),
    );
    expect(await accountRepo.getBalancePaise(cashId), 380000);

    final created = await txRepo.getById(txId);
    await txRepo.update(created!.copyWith(amountPaise: 150000));
    expect(await accountRepo.getBalancePaise(cashId), 350000);

    await txRepo.delete(txId);
    expect(await accountRepo.getBalancePaise(cashId), 500000);
  });

  testWidgets(
    'ExpensesScreen seeds categories and supports add, filter, edit, and delete',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(PocketTrackApp(database: db));

      // Navigate to Expenses tab.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Expenses'),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state and default categories are visible.
      expect(find.text('No expenses recorded'), findsOneWidget);
      expect(find.text('Education'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);

      // Open Add Expense sheet and check validation.
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);

      // Enter valid expense and save.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '250',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes (optional)'),
        'Lunch',
      );
      await tester.tap(find.text('Save Expense'));
      await tester.pumpAndSettle();

      // Verify monthly total and list item appear.
      expect(find.text('₹250'), findsOneWidget);
      expect(find.text('-₹250'), findsOneWidget);
      expect(find.textContaining('Lunch'), findsOneWidget);

      // Filter by Food -> empty (since first alphabetical category is Education); back to All -> visible.
      final foodChip = find.widgetWithText(ChoiceChip, 'Food');
      await tester.ensureVisible(foodChip);
      await tester.pumpAndSettle();
      await tester.tap(foodChip);
      await tester.pumpAndSettle();
      expect(find.text('No expenses recorded'), findsOneWidget);

      final allChip = find.widgetWithText(ChoiceChip, 'All');
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('-₹250'), findsOneWidget);

      // Open details, edit amount, and verify updated total.
      await tester.tap(find.textContaining('Lunch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '300',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('₹300'), findsOneWidget);
      expect(find.text('-₹300'), findsOneWidget);

      // Open details and delete expense.
      await tester.tap(find.textContaining('Lunch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('No expenses recorded'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget);
    },
  );
}
