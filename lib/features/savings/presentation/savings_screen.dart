import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Savings module (Phase 1).
class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Savings Goals',
      subtitle: 'Savings targets and progress tracking will appear here.',
      icon: Icons.savings_rounded,
    );
  }
}
