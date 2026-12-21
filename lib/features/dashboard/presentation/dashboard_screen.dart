import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Dashboard module (Phase 1).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Dashboard',
      subtitle:
          'Monthly overview and quick financial actions will appear here.',
      icon: Icons.dashboard_rounded,
    );
  }
}
