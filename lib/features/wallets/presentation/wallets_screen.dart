import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_screen.dart';

/// Empty destination screen for the Wallets & Payment Methods module (Phase 1).
class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Wallets & Accounts',
      subtitle:
          'Cash, bank accounts, UPI, and internal transfers will appear here.',
      icon: Icons.account_balance_wallet_rounded,
    );
  }
}
