import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Reports & Export module (Phase 1).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Reports & Export',
      subtitle: 'PDF, CSV, Excel exports and backups will appear here.',
      icon: Icons.ios_share_rounded,
    );
  }
}
