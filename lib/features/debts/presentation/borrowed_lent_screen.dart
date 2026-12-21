import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Borrowed & Lent Money module (Phase 1).
class BorrowedLentScreen extends StatelessWidget {
  const BorrowedLentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Borrowed & Lent',
      subtitle: 'Liabilities, receivables, and repayments will appear here.',
      icon: Icons.swap_horiz_rounded,
    );
  }
}
