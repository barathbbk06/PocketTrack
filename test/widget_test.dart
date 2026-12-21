import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pockettrack/app/pockettrack_app.dart';

void main() {
  testWidgets(
    'PocketTrack renders dashboard and supports navigation and theme toggle',
    (WidgetTester tester) async {
      await tester.pumpWidget(const PocketTrackApp());

      // AppBar shows PocketTrack identity and Dashboard placeholder is visible.
      expect(find.text('PocketTrack'), findsOneWidget);
      expect(find.text('Dashboard'), findsAtLeastNWidgets(1));

      // Switch to Expenses via bottom NavigationBar.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Expenses'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Categorized daily expense management will appear here.'),
        findsOneWidget,
      );

      // Open NavigationDrawer and navigate to Investments.
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Investments'));
      await tester.pumpAndSettle();
      expect(
        find.text('Investment contributions and records will appear here.'),
        findsOneWidget,
      );

      // Toggle theme from system/light to dark.
      final materialAppBefore = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(materialAppBefore.themeMode, ThemeMode.system);

      await tester.tap(find.byIcon(Icons.dark_mode_rounded));
      await tester.pumpAndSettle();

      final materialAppAfter = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      expect(materialAppAfter.themeMode, ThemeMode.dark);
    },
  );
}
