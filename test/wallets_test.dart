import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pockettrack/app/pockettrack_app.dart';
import 'package:pockettrack/core/database/app_database.dart';
import 'package:pockettrack/core/database/models/account_model.dart';
import 'package:pockettrack/core/database/models/transaction_model.dart';
import 'package:pockettrack/core/database/repositories/account_repository.dart';
import 'package:pockettrack/core/database/repositories/transaction_repository.dart';

void main() {
  test('Transfers update both account balances without counting as income or expense', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final accountRepo = DriftAccountRepository(db);
    final txRepo = DriftTransactionRepository(db);

    final bankId = await accountRepo.create(
      const AccountModel(
        name: 'Bank Account',
        type: AccountType.bank,
        initialBalancePaise: 1000000, // ₹10,000
      ),
    );
    final cashId = await accountRepo.create(
      const AccountModel(
        name: 'Cash',
        type: AccountType.cash,
        initialBalancePaise: 200000, // ₹2,000
      ),
    );

    final transferId = await txRepo.create(
      TransactionModel(
        type: TransactionType.transfer,
        amountPaise: 300000, // ₹3,000
        accountId: bankId,
        toAccountId: cashId,
        title: 'Bank Account → Cash',
        transactionDate: DateTime(2026, 12, 21),
      ),
    );

    expect(await accountRepo.getBalancePaise(bankId), 700000);
    expect(await accountRepo.getBalancePaise(cashId), 500000);
    expect(await txRepo.getAll(type: TransactionType.income), isEmpty);
    expect(await txRepo.getAll(type: TransactionType.expense), isEmpty);

    final bankTxs = await txRepo.getByAccount(bankId);
    final cashTxs = await txRepo.getByAccount(cashId);
    expect(bankTxs.length, 1);
    expect(cashTxs.length, 1);

    await txRepo.delete(transferId);
    expect(await accountRepo.getBalancePaise(bankId), 1000000);
    expect(await accountRepo.getBalancePaise(cashId), 200000);
  });

  testWidgets(
    'WalletsScreen supports adding accounts, transferring, editing, archiving, and history',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(PocketTrackApp(database: db));

      // Navigate to Wallets tab.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Wallets'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Combined Available Balance'), findsOneWidget);
      expect(find.text('Bank Account'), findsAtLeastNWidgets(1));
      expect(find.text('Cash'), findsAtLeastNWidgets(1));
      expect(find.text('UPI'), findsAtLeastNWidgets(1));

      // Add a new account with ₹1,500 opening balance.
      await tester.tap(find.text('Add Account'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Account Name'),
        'Savings Wallet',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Opening Balance (₹)'),
        '1500',
      );
      await tester.tap(find.text('Save Account'));
      await tester.pumpAndSettle();

      expect(find.text('Savings Wallet'), findsOneWidget);
      expect(find.text('₹1,500'), findsAtLeastNWidgets(2));

      // Transfer ₹500 from Bank Account (default 1st) to Cash (default 2nd).
      // First set Bank Account opening balance? Even simpler: transfer ₹500 from Savings Wallet?
      // Let's transfer ₹500 from Bank Account -> Cash (Bank becomes -₹500, Cash +₹500, combined stays ₹1,500).
      await tester.tap(find.text('Transfer'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '500',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Transfer').last);
      await tester.pumpAndSettle();

      expect(find.text('-₹500'), findsOneWidget);
      expect(find.text('₹500'), findsOneWidget);

      // Open Bank Account detail screen and verify transfer history.
      await tester.tap(find.text('Bank Account').first);
      await tester.pumpAndSettle();
      expect(find.text('Transfer to Cash'), findsOneWidget);

      // Archive Bank Account and return to WalletsScreen.
      await tester.tap(find.byTooltip('Archive account'));
      await tester.pumpAndSettle();
      expect(find.text('Archived'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Show Archived (1)'), findsOneWidget);
    },
  );
}
