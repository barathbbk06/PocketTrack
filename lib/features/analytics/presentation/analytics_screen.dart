import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Analytics module (Phase 1).
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Analytics',
      subtitle: 'Charts, trends, and monthly comparisons will appear here.',
      icon: Icons.pie_chart_rounded,
    );
  }
}
