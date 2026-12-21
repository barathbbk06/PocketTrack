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
  test(
    'Investment CRUD deducts from account balance without counting as expense',
    () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final accountRepo = DriftAccountRepository(db);
      final categoryRepo = DriftCategoryRepository(db);
      final txRepo = DriftTransactionRepository(db);

      final bankId = await accountRepo.create(
        const AccountModel(
          name: 'Bank Account',
          type: AccountType.bank,
          initialBalancePaise: 1000000, // ₹10,000
        ),
      );
      final mfTypeId = await categoryRepo.create(
        const CategoryModel(
          name: 'Mutual Funds',
          type: CategoryType.investment,
          isDefault: true,
        ),
      );

      final txId = await txRepo.create(
        TransactionModel(
          type: TransactionType.investment,
          amountPaise: 250000, // ₹2,500
          accountId: bankId,
          categoryId: mfTypeId,
          title: 'Nifty 50 SIP',
          transactionDate: DateTime(2026, 12, 21),
        ),
      );

      expect(await accountRepo.getBalancePaise(bankId), 750000);
      expect(await txRepo.getAll(type: TransactionType.expense), isEmpty);

      final created = await txRepo.getById(txId);
      await txRepo.update(created!.copyWith(amountPaise: 300000));
      expect(await accountRepo.getBalancePaise(bankId), 700000);

      await txRepo.delete(txId);
      expect(await accountRepo.getBalancePaise(bankId), 1000000);
    },
  );

  testWidgets(
    'InvestmentsScreen seeds types and supports add, filter, edit, and delete',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(PocketTrackApp(database: db));

      // Navigate to Investments via NavigationDrawer.
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Investments'));
      await tester.pumpAndSettle();

      expect(find.text('No investments recorded'), findsOneWidget);
      expect(find.text('Fixed Deposits'), findsOneWidget);
      expect(find.text('Mutual Funds'), findsOneWidget);

      // Open Add Investment sheet and check validation.
      await tester.tap(find.text('Add Investment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Investment'));
      await tester.pumpAndSettle();
      expect(find.text('Investment name is required'), findsOneWidget);
      expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);

      // Enter valid investment and save.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Investment Name'),
        'SBI FD',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount Invested (₹)'),
        '5000',
      );
      await tester.tap(find.text('Save Investment'));
      await tester.pumpAndSettle();

      expect(find.text('₹5,000'), findsAtLeastNWidgets(2));
      expect(find.text('SBI FD'), findsOneWidget);

      // Filter by Mutual Funds -> empty (since first alphabetical type is Fixed Deposits); back to All -> visible.
      final mfChip = find.widgetWithText(ChoiceChip, 'Mutual Funds');
      await tester.ensureVisible(mfChip);
      await tester.pumpAndSettle();
      await tester.tap(mfChip);
      await tester.pumpAndSettle();
      expect(find.text('No investments recorded'), findsOneWidget);

      final allChip = find.widgetWithText(ChoiceChip, 'All');
      await tester.ensureVisible(allChip);
      await tester.pumpAndSettle();
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('SBI FD'), findsOneWidget);

      // Open details, edit amount, and delete.
      await tester.tap(find.text('SBI FD'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount Invested (₹)'),
        '6000',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(find.text('₹6,000'), findsAtLeastNWidgets(2));

      await tester.tap(find.text('SBI FD'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('No investments recorded'), findsOneWidget);
      expect(find.text('₹0'), findsOneWidget);
    },
  );
}
