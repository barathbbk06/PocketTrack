import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'connection/native_connection.dart';
import 'tables/accounts_table.dart';
import 'tables/categories_table.dart';
import 'tables/savings_contributions_table.dart';
import 'tables/savings_goals_table.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

/// Central offline-first Drift SQLite database for PocketTrack.
@DriftDatabase(
  tables: [
    Categories,
    Accounts,
    Transactions,
    SavingsGoals,
    SavingsContributions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? openPocketTrackConnection());

  /// Creates an isolated in-memory database instance for unit tests.
  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(transactions, transactions.sender);
      }
      if (from < 3) {
        await m.createTable(savingsGoals);
        await m.createTable(savingsContributions);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
