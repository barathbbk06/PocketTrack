import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/database/models/savings_models.dart';
import '../../../core/database/repositories/savings_repository.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'savings_goal_detail_screen.dart';
import 'widgets/savings_goal_form_sheet.dart';

/// Savings goals management screen backed by Drift SQLite persistence.
class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key, required this.savingsRepository});

  final SavingsRepository savingsRepository;

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  bool _isLoading = true;
  List<SavingsGoalModel> _goals = const [];

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  Future<void> _reloadData() async {
    final goals = await widget.savingsRepository.getAllGoals();
    if (!mounted) {
      return;
    }
    setState(() {
      _goals = goals;
      _isLoading = false;
    });
  }

  int get _totalSavedPaise {
    var total = 0;
    for (final goal in _goals) {
      total += goal.savedAmountPaise;
    }
    return total;
  }

  List<SavingsGoalModel> get _activeGoals =>
      _goals.where((g) => !g.isCompleted).toList(growable: false);

  List<SavingsGoalModel> get _completedGoals =>
      _goals.where((g) => g.isCompleted).toList(growable: false);

  Future<void> _openCreateGoal() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SavingsGoalFormSheet(
        onSave: (goal) async {
          await widget.savingsRepository.createGoal(goal);
        },
      ),
    );
    if (saved == true) {
      await _reloadData();
    }
  }

  Future<void> _openGoalDetail(SavingsGoalModel goal) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => SavingsGoalDetailScreen(
          goal: goal,
          savingsRepository: widget.savingsRepository,
        ),
      ),
    );
    if (changed == true) {
      await _reloadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final active = _activeGoals;
    final completed = _completedGoals;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Saved',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatInr(_totalSavedPaise),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.savings,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _openCreateGoal,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Goal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_goals.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Icon(
                    Icons.savings_rounded,
                    size: 32,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No savings goals yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "New Goal" to start tracking a savings target.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (active.isNotEmpty) ...[
            Text('Active Goals', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...active.map(
              (goal) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _GoalCard(
                  goal: goal,
                  onTap: () => _openGoalDetail(goal),
                ),
              ),
            ),
          ],
          if (completed.isNotEmpty) ...[
            if (active.isNotEmpty) const SizedBox(height: 4),
            Text('Completed Goals', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...completed.map(
              (goal) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _GoalCard(
                  goal: goal,
                  onTap: () => _openGoalDetail(goal),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onTap});

  final SavingsGoalModel goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      goal.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${goal.progressPercent}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.savings,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: goal.progressRatio,
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${formatInr(goal.savedAmountPaise)} / ${formatInr(goal.targetAmountPaise)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    goal.isCompleted
                        ? 'Completed'
                        : '${formatInr(goal.remainingAmountPaise)} left • ${DateFormatter.shortDate(goal.targetDate)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
