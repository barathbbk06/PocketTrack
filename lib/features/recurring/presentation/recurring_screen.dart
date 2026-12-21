import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Recurring Expenses module (Phase 1).
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Recurring Expenses',
      subtitle: 'Scheduled payments and reminders will appear here.',
      icon: Icons.autorenew_rounded,
    );
  }
}
