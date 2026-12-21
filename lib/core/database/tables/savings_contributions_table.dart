import 'package:drift/drift.dart';

import 'savings_goals_table.dart';

/// Drift table definition for savings goal contributions.
/// Contribution amounts are stored as integer paise.
class SavingsContributions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId =>
      integer().references(SavingsGoals, #id, onDelete: KeyAction.cascade)();
  IntColumn get amountPaise => integer()();
  DateTimeColumn get contributionDate => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
