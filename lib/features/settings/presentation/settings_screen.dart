import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Settings & Security module (Phase 1).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Settings & Security',
      subtitle:
          'Theme, PIN/biometric lock, and sync preferences will appear here.',
      icon: Icons.settings_rounded,
    );
  }
}
