import 'package:flutter_test/flutter_test.dart';
import 'package:pockettrack/core/database/app_database.dart';
import 'package:pockettrack/core/database/models/account_model.dart';
import 'package:pockettrack/core/database/models/category_model.dart';
import 'package:pockettrack/core/database/models/transaction_model.dart';
import 'package:pockettrack/core/database/repositories/account_repository.dart';
import 'package:pockettrack/core/database/repositories/category_repository.dart';
import 'package:pockettrack/core/database/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository categoryRepo;
  late AccountRepository accountRepo;
  late TransactionRepository transactionRepo;

  setUp(() {
    db = AppDatabase.inMemory();
    categoryRepo = DriftCategoryRepository(db);
    accountRepo = DriftAccountRepository(db);
    transactionRepo = DriftTransactionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'AppDatabase initializes at schemaVersion 3 with foreign keys enabled',
    () async {
      expect(db.schemaVersion, 3);
      final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(result.data['foreign_keys'], 1);
    },
  );

  test(
    'CategoryRepository supports insert, read, update, and delete',
    () async {
      final id = await categoryRepo.create(
        const CategoryModel(
          name: 'Food',
          type: CategoryType.expense,
          iconName: 'restaurant',
          isDefault: true,
        ),
      );
      expect(id, greaterThan(0));

      final created = await categoryRepo.getById(id);
      expect(created, isNotNull);
      expect(created!.name, 'Food');
      expect(created.type, CategoryType.expense);
      expect(created.isDefault, isTrue);

      final updatedOk = await categoryRepo.update(
        created.copyWith(name: 'Food & Dining'),
      );
      expect(updatedOk, isTrue);

      final updated = await categoryRepo.getById(id);
      expect(updated!.name, 'Food & Dining');

      final deletedCount = await categoryRepo.delete(id);
      expect(deletedCount, 1);
      expect(await categoryRepo.getById(id), isNull);
    },
  );

  test(
    'AccountRepository stores integer paise and supports full CRUD',
    () async {
      final id = await accountRepo.create(
        const AccountModel(
          name: 'HDFC Savings',
          type: AccountType.bank,
          initialBalancePaise: 250050, // ₹2,500.50
        ),
      );

      final created = await accountRepo.getById(id);
      expect(created, isNotNull);
      expect(created!.name, 'HDFC Savings');
      expect(created.type, AccountType.bank);
      expect(created.initialBalancePaise, 250050);

      await accountRepo.update(
        created.copyWith(initialBalancePaise: 300000, isArchived: true),
      );

      final activeList = await accountRepo.getAll();
      expect(activeList, isEmpty);

      final allList = await accountRepo.getAll(includeArchived: true);
      expect(allList.length, 1);
      expect(allList.first.initialBalancePaise, 300000);

      expect(await accountRepo.delete(id), 1);
      expect(await accountRepo.getById(id), isNull);
    },
  );

  test('TransactionRepository supports insert, read, update, and delete with integer paise', () async {
    final accountId = await accountRepo.create(
      const AccountModel(
        name: 'Cash Wallet',
        type: AccountType.cash,
        initialBalancePaise: 100000,
      ),
    );
    final categoryId = await categoryRepo.create(
      const CategoryModel(name: 'Transport', type: CategoryType.expense),
    );

    final txDate = DateTime(2026, 12, 21, 10, 30);
    final txId = await transactionRepo.create(
      TransactionModel(
        type: TransactionType.expense,
        amountPaise: 45000, // ₹450
        accountId: accountId,
        categoryId: categoryId,
        title: 'Metro Pass',
        note: 'Monthly recharge',
        transactionDate: txDate,
      ),
    );

    final created = await transactionRepo.getById(txId);
    expect(created, isNotNull);
    expect(created!.amountPaise, 45000);
    expect(created.accountId, accountId);
    expect(created.categoryId, categoryId);
    expect(created.title, 'Metro Pass');

    final updatedOk = await transactionRepo.update(
      created.copyWith(amountPaise: 50000, title: 'Metro Pass Updated'),
    );
    expect(updatedOk, isTrue);

    final allExpenses = await transactionRepo.getAll(
      type: TransactionType.expense,
    );
    expect(allExpenses.length, 1);
    expect(allExpenses.first.amountPaise, 50000);
    expect(allExpenses.first.title, 'Metro Pass Updated');

    expect(await transactionRepo.delete(txId), 1);
    expect(await transactionRepo.getById(txId), isNull);
  });
}
