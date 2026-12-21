import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/database/app_database.dart';
import '../core/database/repositories/account_repository.dart';
import '../core/database/repositories/category_repository.dart';
import '../core/database/repositories/savings_repository.dart';
import '../core/database/repositories/transaction_repository.dart';
import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';

/// Root widget for the PocketTrack application.
class PocketTrackApp extends StatefulWidget {
  const PocketTrackApp({super.key, this.database});

  /// Optional database override (used by tests to inject an in-memory instance).
  final AppDatabase? database;

  @override
  State<PocketTrackApp> createState() => _PocketTrackAppState();
}

class _PocketTrackAppState extends State<PocketTrackApp> {
  ThemeMode _themeMode = ThemeMode.system;
  AppDatabase? _ownedDatabase;
  late final AppDatabase _database;
  late final CategoryRepository _categoryRepository;
  late final AccountRepository _accountRepository;
  late final TransactionRepository _transactionRepository;
  late final SavingsRepository _savingsRepository;

  @override
  void initState() {
    super.initState();
    if (widget.database != null) {
      _database = widget.database!;
    } else {
      _ownedDatabase = AppDatabase();
      _database = _ownedDatabase!;
    }
    _categoryRepository = DriftCategoryRepository(_database);
    _accountRepository = DriftAccountRepository(_database);
    _transactionRepository = DriftTransactionRepository(_database);
    _savingsRepository = DriftSavingsRepository(_database);
  }

  @override
  void dispose() {
    _ownedDatabase?.close();
    super.dispose();
  }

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
      home: MainShell(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
        categoryRepository: _categoryRepository,
        accountRepository: _accountRepository,
        transactionRepository: _transactionRepository,
        savingsRepository: _savingsRepository,
      ),
    );
  }
}
