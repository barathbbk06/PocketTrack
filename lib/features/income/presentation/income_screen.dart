import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Income module (Phase 1).
class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Income',
      subtitle:
          'Pocket money, scholarships, and income tracking will appear here.',
      icon: Icons.arrow_downward_rounded,
    );
  }
}
