import 'dart:math' as math;

/// Domain model representing a savings goal with computed progress.
/// Monetary amounts are stored as integer paise.
class SavingsGoalModel {
  const SavingsGoalModel({
    this.id,
    required this.name,
    required this.targetAmountPaise,
    this.savedAmountPaise = 0,
    required this.startDate,
    required this.targetDate,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final int targetAmountPaise;
  final int savedAmountPaise;
  final DateTime startDate;
  final DateTime targetDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get remainingAmountPaise =>
      math.max(0, targetAmountPaise - savedAmountPaise);

  double get progressRatio {
    if (targetAmountPaise <= 0) {
      return 0;
    }
    return (savedAmountPaise / targetAmountPaise).clamp(0.0, 1.0);
  }

  int get progressPercent => (progressRatio * 100).round();

  bool get isCompleted =>
      targetAmountPaise > 0 && savedAmountPaise >= targetAmountPaise;

  SavingsGoalModel copyWith({
    int? id,
    String? name,
    int? targetAmountPaise,
    int? savedAmountPaise,
    DateTime? startDate,
    DateTime? targetDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsGoalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmountPaise: targetAmountPaise ?? this.targetAmountPaise,
      savedAmountPaise: savedAmountPaise ?? this.savedAmountPaise,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Domain model representing a contribution toward a savings goal.
class SavingsContributionModel {
  const SavingsContributionModel({
    this.id,
    required this.goalId,
    required this.amountPaise,
    required this.contributionDate,
    this.note,
    this.createdAt,
  });

  final int? id;
  final int goalId;
  final int amountPaise;
  final DateTime contributionDate;
  final String? note;
  final DateTime? createdAt;
}
