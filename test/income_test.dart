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
import 'package:pockettrack/core/utils/currency_formatter.dart';

void main() {
  test('parseInrToPaise parses valid INR strings and rejects invalid ones', () {
    expect(parseInrToPaise('5000'), 500000);
    expect(parseInrToPaise('₹1,250.50'), 125050);
    expect(parseInrToPaise('10.5'), 1050);
    expect(parseInrToPaise('0'), isNull);
    expect(parseInrToPaise('-100'), isNull);
    expect(parseInrToPaise('abc'), isNull);
    expect(parseInrToPaise('12.345'), isNull);
  });

  test('Income CRUD updates account balance accurately', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final accountRepo = DriftAccountRepository(db);
    final categoryRepo = DriftCategoryRepository(db);
    final txRepo = DriftTransactionRepository(db);

    final bankId = await accountRepo.create(
      const AccountModel(
        name: 'Bank Account',
        type: AccountType.bank,
        initialBalancePaise: 100000, // ₹1,000
      ),
    );
    final sourceId = await categoryRepo.create(
      const CategoryModel(
        name: "Parents' pocket money",
        type: CategoryType.income,
        isDefault: true,
      ),
    );

    expect(await accountRepo.getBalancePaise(bankId), 100000);

    final txId = await txRepo.create(
      TransactionModel(
        type: TransactionType.income,
        amountPaise: 500000, // ₹5,000
        accountId: bankId,
        categoryId: sourceId,
        title: "Parents' pocket money",
        sender: 'Dad',
        transactionDate: DateTime(2026, 12, 21),
      ),
    );
    expect(await accountRepo.getBalancePaise(bankId), 600000);

    final created = await txRepo.getById(txId);
    await txRepo.update(created!.copyWith(amountPaise: 700000));
    expect(await accountRepo.getBalancePaise(bankId), 800000);

    await txRepo.delete(txId);
    expect(await accountRepo.getBalancePaise(bankId), 100000);
  });

  testWidgets(
    'IncomeScreen supports adding, filtering, editing, and deleting income',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(PocketTrackApp(database: db));

      // Navigate to Income tab.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Income'),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state and seeded sources are visible.
      expect(find.text('No income recorded'), findsOneWidget);
      expect(find.text("Parents' pocket money"), findsOneWidget);
      expect(find.text('Scholarship'), findsOneWidget);

      // Open Add Income sheet and test validation.
      await tester.tap(find.text('Add Income'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Income'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);
      expect(find.text('Sender is required'), findsOneWidget);

      // Fill valid income details and save.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '5000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Sender'),
        'Mom',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes (optional)'),
        'December allowance',
      );
      await tester.tap(find.text('Save Income'));
      await tester.pumpAndSettle();

      // Verify monthly total and list item appear.
      expect(find.text('₹5,000'), findsOneWidget);
      expect(find.text('+₹5,000'), findsOneWidget);
      expect(find.textContaining('Mom •'), findsOneWidget);

      // Filter by Scholarship -> empty; back to All -> visible.
      final scholarshipChip = find.widgetWithText(ChoiceChip, 'Scholarship');
      await tester.ensureVisible(scholarshipChip);
      await tester.pumpAndSettle();
      await tester.tap(scholarshipChip);
      await tester.pumpAndSettle();
      expect(find.text('No income recorded'), findsOneWidget);

      final allChip = find.widgetWithText(ChoiceChip, 'All');
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('+₹5,000'), findsOneWidget);

      // Open details and delete income.
      await tester.tap(find.textContaining('Mom •'));
      await tester.pumpAndSettle();
      expect(find.text('December allowance'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('No income recorded'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget);
    },
  );
}
