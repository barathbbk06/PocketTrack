import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pockettrack/app/pockettrack_app.dart';
import 'package:pockettrack/core/database/app_database.dart';
import 'package:pockettrack/core/utils/currency_formatter.dart';

void main() {
  test('formatInr formats integer paise with Indian grouping', () {
    expect(formatInr(0), '₹0');
    expect(formatInr(1450000), '₹14,500');
    expect(formatInr(10000000), '₹1,00,000');
    expect(formatInr(-45000), '-₹450');
    expect(formatInr(1500000, showPositiveSign: true), '+₹15,000');
    expect(formatInr(12550), '₹125.50');
  });

  testWidgets(
    'Dashboard UI displays summaries, actions, overview, and transactions',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await tester.pumpWidget(PocketTrackApp(database: db));

      // Balance & summaries
      expect(find.text('Available Balance'), findsOneWidget);
      expect(find.text('₹14,500'), findsOneWidget);
      expect(find.text('₹32,000'), findsOneWidget);
      expect(find.text('₹12,500'), findsOneWidget);
      expect(find.text('Investments This Month'), findsOneWidget);
      expect(find.text('₹5,000'), findsOneWidget);

      // Quick actions
      expect(find.text('Add Income'), findsOneWidget);
      expect(find.text('Add Expense'), findsOneWidget);

      await tester.tap(find.text('Add Income'));
      await tester.pump();
      expect(
        find.text('Add Income will be implemented in a later phase.'),
        findsOneWidget,
      );

      // Scroll down to verify spending overview and recent transactions
      await tester.scrollUntilVisible(
        find.text('Recent Transactions'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Monthly Spending Overview'), findsOneWidget);
      expect(find.text('Recent Transactions'), findsOneWidget);
      expect(find.text('Pocket Money'), findsOneWidget);
      expect(find.text('Lunch & Groceries'), findsOneWidget);
    },
  );
}
