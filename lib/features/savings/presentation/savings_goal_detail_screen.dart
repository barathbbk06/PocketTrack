import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/database/models/savings_models.dart';
import '../../../core/database/repositories/savings_repository.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import 'widgets/contribution_form_sheet.dart';
import 'widgets/savings_goal_form_sheet.dart';

/// Displays a savings goal's progress, edit/delete actions, and contribution history.
class SavingsGoalDetailScreen extends StatefulWidget {
  const SavingsGoalDetailScreen({
    super.key,
    required this.goal,
    required this.savingsRepository,
  });

  final SavingsGoalModel goal;
  final SavingsRepository savingsRepository;

  @override
  State<SavingsGoalDetailScreen> createState() =>
      _SavingsGoalDetailScreenState();
}

class _SavingsGoalDetailScreenState extends State<SavingsGoalDetailScreen> {
  late SavingsGoalModel _goal;
  List<SavingsContributionModel> _contributions = const [];
  bool _isLoading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _goal = widget.goal;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final goalId = _goal.id!;
    final freshGoal = await widget.savingsRepository.getGoalById(goalId);
    final contributions = await widget.savingsRepository
        .getContributionsForGoal(goalId);

    if (!mounted) {
      return;
    }

    setState(() {
      if (freshGoal != null) {
        _goal = freshGoal;
      }
      _contributions = contributions;
      _isLoading = false;
    });
  }

  Future<void> _addContribution() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ContributionFormSheet(
        goalId: _goal.id!,
        onSave: (c) async {
          await widget.savingsRepository.addContribution(c);
        },
      ),
    );
    if (saved == true) {
      _changed = true;
      await _loadDetails();
    }
  }

  Future<void> _editGoal() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SavingsGoalFormSheet(
        existing: _goal,
        onSave: (updated) async {
          await widget.savingsRepository.updateGoal(updated);
        },
      ),
    );
    if (saved == true) {
      _changed = true;
      await _loadDetails();
    }
  }

  Future<void> _deleteGoal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal'),
        content: Text('Delete "${_goal.name}" and its contributions?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && _goal.id != null) {
      await widget.savingsRepository.deleteGoal(_goal.id!);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<void> _deleteContribution(SavingsContributionModel item) async {
    if (item.id == null) {
      return;
    }
    await widget.savingsRepository.deleteContribution(item.id!);
    _changed = true;
    await _loadDetails();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_changed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_goal.name),
          actions: [
            IconButton(
              tooltip: 'Edit goal',
              onPressed: _editGoal,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete goal',
              onPressed: _deleteGoal,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_goal.progressPercent}% Complete',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.savings,
                                  ),
                                ),
                                if (_goal.isCompleted)
                                  Chip(
                                    label: const Text('Completed'),
                                    visualDensity: VisualDensity.compact,
                                    avatar: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: _goal.progressRatio,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatColumn(
                                  label: 'Saved',
                                  value: formatInr(_goal.savedAmountPaise),
                                ),
                                _StatColumn(
                                  label: 'Remaining',
                                  value: formatInr(_goal.remainingAmountPaise),
                                ),
                                _StatColumn(
                                  label: 'Target',
                                  value: formatInr(_goal.targetAmountPaise),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${DateFormatter.shortDate(_goal.startDate)} → ${DateFormatter.fullDate(_goal.targetDate)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _addContribution,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add Contribution'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Contribution History',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (_contributions.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No contributions yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      Card(
                        child: Column(
                          children: List.generate(_contributions.length, (
                            index,
                          ) {
                            final item = _contributions[index];
                            final isLast = index == _contributions.length - 1;
                            final subtitle = [
                              DateFormatter.fullDate(item.contributionDate),
                              if (item.note != null && item.note!.isNotEmpty)
                                item.note!,
                            ].join(' • ');

                            return Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    formatInr(
                                      item.amountPaise,
                                      showPositiveSign: true,
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.savings,
                                    ),
                                  ),
                                  subtitle: Text(subtitle),
                                  trailing: IconButton(
                                    tooltip: 'Delete contribution',
                                    onPressed: () => _deleteContribution(item),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                if (!isLast)
                                  Divider(
                                    height: 1,
                                    color: colorScheme.outline.withValues(
                                      alpha: 0.25,
                                    ),
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
