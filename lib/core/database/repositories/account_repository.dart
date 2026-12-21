import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/account_model.dart';
import '../models/transaction_model.dart';

/// Repository interface for managing wallets and payment accounts.
abstract class AccountRepository {
  Future<int> create(AccountModel account);
  Future<AccountModel?> getById(int id);
  Future<List<AccountModel>> getAll({bool includeArchived = false});
  Stream<List<AccountModel>> watchAll({bool includeArchived = false});
  Future<int> getBalancePaise(int accountId);
  Future<bool> update(AccountModel account);
  Future<int> delete(int id);
}

/// Drift-backed implementation of [AccountRepository].
class DriftAccountRepository implements AccountRepository {
  const DriftAccountRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int> create(AccountModel account) {
    return _db
        .into(_db.accounts)
        .insert(
          AccountsCompanion.insert(
            name: account.name,
            type: account.type.name,
            initialBalancePaise: Value(account.initialBalancePaise),
            isArchived: Value(account.isArchived),
          ),
        );
  }

  @override
  Future<AccountModel?> getById(int id) async {
    final row = await (_db.select(
      _db.accounts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  @override
  Future<List<AccountModel>> getAll({bool includeArchived = false}) async {
    final query = _db.select(_db.accounts)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    final rows = await query.get();
    return rows.map(_toModel).toList(growable: false);
  }

  @override
  Stream<List<AccountModel>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.accounts)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    return query.watch().map(
      (rows) => rows.map(_toModel).toList(growable: false),
    );
  }

  @override
  Future<int> getBalancePaise(int accountId) async {
    final account = await getById(accountId);
    if (account == null) {
      throw ArgumentError('Account $accountId not found.');
    }

    final rows =
        await (_db.select(_db.transactions)..where(
              (t) =>
                  t.accountId.equals(accountId) |
                  t.toAccountId.equals(accountId),
            ))
            .get();

    var balance = account.initialBalancePaise;
    for (final row in rows) {
      final type = TransactionType.fromName(row.type);
      switch (type) {
        case TransactionType.income:
          if (row.accountId == accountId) {
            balance += row.amountPaise;
          }
        case TransactionType.expense:
        case TransactionType.investment:
          if (row.accountId == accountId) {
            balance -= row.amountPaise;
          }
        case TransactionType.transfer:
          if (row.accountId == accountId) {
            balance -= row.amountPaise;
          }
          if (row.toAccountId == accountId) {
            balance += row.amountPaise;
          }
      }
    }
    return balance;
  }

  @override
  Future<bool> update(AccountModel account) {
    final id = account.id;
    if (id == null) {
      throw ArgumentError('Cannot update an AccountModel without an id.');
    }
    return (_db.update(_db.accounts)..where((t) => t.id.equals(id)))
        .write(
          AccountsCompanion(
            name: Value(account.name),
            type: Value(account.type.name),
            initialBalancePaise: Value(account.initialBalancePaise),
            isArchived: Value(account.isArchived),
            updatedAt: Value(DateTime.now()),
          ),
        )
        .then((count) => count > 0);
  }

  @override
  Future<int> delete(int id) {
    return (_db.delete(_db.accounts)..where((t) => t.id.equals(id))).go();
  }

  AccountModel _toModel(Account row) {
    return AccountModel(
      id: row.id,
      name: row.name,
      type: AccountType.fromName(row.type),
      initialBalancePaise: row.initialBalancePaise,
      isArchived: row.isArchived,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
