import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';

/// Root widget for the PocketTrack application.
class PocketTrackApp extends StatefulWidget {
  const PocketTrackApp({super.key});

  @override
  State<PocketTrackApp> createState() => _PocketTrackAppState();
}

class _PocketTrackAppState extends State<PocketTrackApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      final isCurrentlyDark =
          _themeMode == ThemeMode.dark ||
          (_themeMode == ThemeMode.system &&
              WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                  Brightness.dark);
      _themeMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: MainShell(themeMode: _themeMode, onToggleTheme: _toggleTheme),
    );
  }
}
