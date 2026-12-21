import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pockettrack/app/pockettrack_app.dart';
import 'package:pockettrack/core/database/app_database.dart';
import 'package:pockettrack/core/database/models/savings_models.dart';
import 'package:pockettrack/core/database/models/transaction_model.dart';
import 'package:pockettrack/core/database/repositories/savings_repository.dart';
import 'package:pockettrack/core/database/repositories/transaction_repository.dart';

void main() {
  test('SavingsRepository supports goal CRUD, contributions, progress, and does not count as expenses', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    final savingsRepo = DriftSavingsRepository(db);
    final txRepo = DriftTransactionRepository(db);

    final goalId = await savingsRepo.createGoal(
      SavingsGoalModel(
        name: 'New Laptop',
        targetAmountPaise: 1000000, // ₹10,000
        startDate: DateTime(2026, 12, 1),
        targetDate: DateTime(2027, 3, 1),
      ),
    );

    final initial = await savingsRepo.getGoalById(goalId);
    expect(initial, isNotNull);
    expect(initial!.savedAmountPaise, 0);
    expect(initial.remainingAmountPaise, 1000000);
    expect(initial.progressPercent, 0);
    expect(initial.isCompleted, isFalse);

    await savingsRepo.addContribution(
      SavingsContributionModel(
        goalId: goalId,
        amountPaise: 400000, // ₹4,000
        contributionDate: DateTime(2026, 12, 10),
        note: 'First deposit',
      ),
    );

    final mid = await savingsRepo.getGoalById(goalId);
    expect(mid!.savedAmountPaise, 400000);
    expect(mid.remainingAmountPaise, 600000);
    expect(mid.progressPercent, 40);
    expect(mid.isCompleted, isFalse);

    await savingsRepo.addContribution(
      SavingsContributionModel(
        goalId: goalId,
        amountPaise: 600000, // ₹6,000
        contributionDate: DateTime(2026, 12, 20),
      ),
    );

    final completed = await savingsRepo.getGoalById(goalId);
    expect(completed!.savedAmountPaise, 1000000);
    expect(completed.remainingAmountPaise, 0);
    expect(completed.progressPercent, 100);
    expect(completed.isCompleted, isTrue);

    // Contributions must not count as consumption expenses.
    expect(await txRepo.getAll(type: TransactionType.expense), isEmpty);

    // Deleting goal cascades to its contributions.
    await savingsRepo.deleteGoal(goalId);
    expect(await savingsRepo.getGoalById(goalId), isNull);
    expect(await savingsRepo.getContributionsForGoal(goalId), isEmpty);
  });

  testWidgets(
    'SavingsScreen supports creating goals, adding contributions, and completing goals',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(PocketTrackApp(database: db));

      // Navigate to Savings via NavigationDrawer.
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();

      expect(find.text('No savings goals yet'), findsOneWidget);

      // Create a new goal.
      await tester.tap(find.text('New Goal'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Goal Name'),
        'Emergency Fund',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Target Amount (₹)'),
        '10000',
      );
      await tester.tap(find.text('Create Goal'));
      await tester.pumpAndSettle();

      expect(find.text('Active Goals'), findsOneWidget);
      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);

      // Open goal detail and add ₹5,000 contribution.
      await tester.tap(find.text('Emergency Fund'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Contribution'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '5000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes (optional)'),
        'December savings',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('50% Complete'), findsOneWidget);
      expect(find.text('+₹5,000'), findsOneWidget);
      expect(find.textContaining('December savings'), findsOneWidget);

      // Add another ₹5,000 to complete the goal.
      await tester.tap(find.text('Add Contribution'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount (₹)'),
        '5000',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('100% Complete'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      // Return to SavingsScreen and verify it appears under Completed Goals.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Completed Goals'), findsOneWidget);
      expect(find.text('₹10,000'), findsOneWidget);
    },
  );
}
