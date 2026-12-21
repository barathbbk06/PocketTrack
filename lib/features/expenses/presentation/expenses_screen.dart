import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Expenses module (Phase 1).
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Expenses',
      subtitle: 'Categorized daily expense management will appear here.',
      icon: Icons.receipt_long_rounded,
    );
  }
}
