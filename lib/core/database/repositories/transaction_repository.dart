import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/transaction_model.dart';

/// Repository interface for managing financial transactions.
abstract class TransactionRepository {
  Future<int> create(TransactionModel transaction);
  Future<TransactionModel?> getById(int id);
  Future<List<TransactionModel>> getAll({TransactionType? type});
  Future<List<TransactionModel>> getByAccount(int accountId);
  Stream<List<TransactionModel>> watchAll({TransactionType? type});
  Future<bool> update(TransactionModel transaction);
  Future<int> delete(int id);
}

/// Drift-backed implementation of [TransactionRepository].
class DriftTransactionRepository implements TransactionRepository {
  const DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int> create(TransactionModel transaction) {
    return _db
        .into(_db.transactions)
        .insert(
          TransactionsCompanion.insert(
            type: transaction.type.name,
            amountPaise: transaction.amountPaise,
            accountId: transaction.accountId,
            toAccountId: Value(transaction.toAccountId),
            categoryId: Value(transaction.categoryId),
            title: transaction.title,
            sender: Value(transaction.sender),
            note: Value(transaction.note),
            transactionDate: transaction.transactionDate,
          ),
        );
  }

  @override
  Future<TransactionModel?> getById(int id) async {
    final row = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toModel(row);
  }

  @override
  Future<List<TransactionModel>> getAll({TransactionType? type}) async {
    final query = _db.select(_db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);
    if (type != null) {
      query.where((t) => t.type.equals(type.name));
    }
    final rows = await query.get();
    return rows.map(_toModel).toList(growable: false);
  }

  @override
  Future<List<TransactionModel>> getByAccount(int accountId) async {
    final query = _db.select(_db.transactions)
      ..where(
        (t) => t.accountId.equals(accountId) | t.toAccountId.equals(accountId),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);
    final rows = await query.get();
    return rows.map(_toModel).toList(growable: false);
  }

  @override
  Stream<List<TransactionModel>> watchAll({TransactionType? type}) {
    final query = _db.select(_db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);
    if (type != null) {
      query.where((t) => t.type.equals(type.name));
    }
    return query.watch().map(
      (rows) => rows.map(_toModel).toList(growable: false),
    );
  }

  @override
  Future<bool> update(TransactionModel transaction) {
    final id = transaction.id;
    if (id == null) {
      throw ArgumentError('Cannot update a TransactionModel without an id.');
    }
    return (_db.update(_db.transactions)..where((t) => t.id.equals(id)))
        .write(
          TransactionsCompanion(
            type: Value(transaction.type.name),
            amountPaise: Value(transaction.amountPaise),
            accountId: Value(transaction.accountId),
            toAccountId: Value(transaction.toAccountId),
            categoryId: Value(transaction.categoryId),
            title: Value(transaction.title),
            sender: Value(transaction.sender),
            note: Value(transaction.note),
            transactionDate: Value(transaction.transactionDate),
            updatedAt: Value(DateTime.now()),
          ),
        )
        .then((count) => count > 0);
  }

  @override
  Future<int> delete(int id) {
    return (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  TransactionModel _toModel(Transaction row) {
    return TransactionModel(
      id: row.id,
      type: TransactionType.fromName(row.type),
      amountPaise: row.amountPaise,
      accountId: row.accountId,
      toAccountId: row.toAccountId,
      categoryId: row.categoryId,
      title: row.title,
      sender: row.sender,
      note: row.note,
      transactionDate: row.transactionDate,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
