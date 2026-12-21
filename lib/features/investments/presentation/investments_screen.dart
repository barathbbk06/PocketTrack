import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Investments module (Phase 1).
class InvestmentsScreen extends StatelessWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Investments',
      subtitle: 'Investment contributions and records will appear here.',
      icon: Icons.trending_up_rounded,
    );
  }
}
