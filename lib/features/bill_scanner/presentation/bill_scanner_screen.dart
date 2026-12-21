import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Bill Scanner module (Phase 1).
class BillScannerScreen extends StatelessWidget {
  const BillScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Bill Scanner',
      subtitle: 'Receipt scanning and OCR extraction will appear here.',
      icon: Icons.document_scanner_rounded,
    );
  }
}
