import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/savings_models.dart';

/// Repository interface for managing savings goals and contributions.
abstract class SavingsRepository {
  Future<int> createGoal(SavingsGoalModel goal);
  Future<SavingsGoalModel?> getGoalById(int id);
  Future<List<SavingsGoalModel>> getAllGoals();
  Future<bool> updateGoal(SavingsGoalModel goal);
  Future<int> deleteGoal(int id);

  Future<int> addContribution(SavingsContributionModel contribution);
  Future<List<SavingsContributionModel>> getContributionsForGoal(int goalId);
  Future<int> deleteContribution(int id);
}

/// Drift-backed implementation of [SavingsRepository].
class DriftSavingsRepository implements SavingsRepository {
  const DriftSavingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<int> createGoal(SavingsGoalModel goal) {
    return _db
        .into(_db.savingsGoals)
        .insert(
          SavingsGoalsCompanion.insert(
            name: goal.name,
            targetAmountPaise: goal.targetAmountPaise,
            startDate: goal.startDate,
            targetDate: goal.targetDate,
          ),
        );
  }

  @override
  Future<SavingsGoalModel?> getGoalById(int id) async {
    final row = await (_db.select(
      _db.savingsGoals,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    final savedPaise = await _sumContributionsForGoal(id);
    return _goalToModel(row, savedPaise);
  }

  @override
  Future<List<SavingsGoalModel>> getAllGoals() async {
    final rows = await (_db.select(
      _db.savingsGoals,
    )..orderBy([(t) => OrderingTerm.asc(t.targetDate)])).get();

    final contributions = await _db.select(_db.savingsContributions).get();
    final savedByGoal = <int, int>{};
    for (final c in contributions) {
      savedByGoal[c.goalId] = (savedByGoal[c.goalId] ?? 0) + c.amountPaise;
    }

    return rows
        .map((row) => _goalToModel(row, savedByGoal[row.id] ?? 0))
        .toList(growable: false);
  }

  @override
  Future<bool> updateGoal(SavingsGoalModel goal) {
    final id = goal.id;
    if (id == null) {
      throw ArgumentError('Cannot update a SavingsGoalModel without an id.');
    }
    return (_db.update(_db.savingsGoals)..where((t) => t.id.equals(id)))
        .write(
          SavingsGoalsCompanion(
            name: Value(goal.name),
            targetAmountPaise: Value(goal.targetAmountPaise),
            startDate: Value(goal.startDate),
            targetDate: Value(goal.targetDate),
            updatedAt: Value(DateTime.now()),
          ),
        )
        .then((count) => count > 0);
  }

  @override
  Future<int> deleteGoal(int id) {
    return (_db.delete(_db.savingsGoals)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<int> addContribution(SavingsContributionModel contribution) {
    return _db
        .into(_db.savingsContributions)
        .insert(
          SavingsContributionsCompanion.insert(
            goalId: contribution.goalId,
            amountPaise: contribution.amountPaise,
            contributionDate: contribution.contributionDate,
            note: Value(contribution.note),
          ),
        );
  }

  @override
  Future<List<SavingsContributionModel>> getContributionsForGoal(
    int goalId,
  ) async {
    final rows =
        await (_db.select(_db.savingsContributions)
              ..where((t) => t.goalId.equals(goalId))
              ..orderBy([(t) => OrderingTerm.desc(t.contributionDate)]))
            .get();
    return rows.map(_contributionToModel).toList(growable: false);
  }

  @override
  Future<int> deleteContribution(int id) {
    return (_db.delete(
      _db.savingsContributions,
    )..where((t) => t.id.equals(id))).go();
  }

  Future<int> _sumContributionsForGoal(int goalId) async {
    final rows = await (_db.select(
      _db.savingsContributions,
    )..where((t) => t.goalId.equals(goalId))).get();
    var total = 0;
    for (final row in rows) {
      total += row.amountPaise;
    }
    return total;
  }

  SavingsGoalModel _goalToModel(SavingsGoal row, int savedAmountPaise) {
    return SavingsGoalModel(
      id: row.id,
      name: row.name,
      targetAmountPaise: row.targetAmountPaise,
      savedAmountPaise: savedAmountPaise,
      startDate: row.startDate,
      targetDate: row.targetDate,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  SavingsContributionModel _contributionToModel(SavingsContribution row) {
    return SavingsContributionModel(
      id: row.id,
      goalId: row.goalId,
      amountPaise: row.amountPaise,
      contributionDate: row.contributionDate,
      note: row.note,
      createdAt: row.createdAt,
    );
  }
}
